import db from '@adonisjs/lucid/services/db'
import type { TransactionClientContract } from '@adonisjs/lucid/types/database'
import LibraryQueries from '../queries/library_queries.js'
export class LibraryError extends Error {
  constructor(
    public status: number,
    message: string
  ) {
    super(message)
  }
}

const DAY_MS = 86_400_000

/**
 * Minimal shape needed to decide whether a loan is overdue.
 * "Overdue" is never stored: it is derived from status, due_at and returned_at.
 */
export interface OverdueCandidate {
  status: string
  due_at: Date | string | null
  returned_at: Date | string | null
}

/** approved + due_at in the past + not returned */
export function isLoanOverdue(loan: OverdueCandidate, now: Date = new Date()) {
  if (loan.status !== 'approved' || loan.returned_at !== null || !loan.due_at) return false
  return new Date(loan.due_at).getTime() < now.getTime()
}

/** Whole days past due_at, minimum 1 once overdue (2 hours late = 1 day); 0 when not overdue. */
export function daysOverdue(loan: OverdueCandidate, now: Date = new Date()) {
  if (!isLoanOverdue(loan, now)) return 0
  return Math.max(1, Math.floor((now.getTime() - new Date(loan.due_at!).getTime()) / DAY_MS))
}

export function withOverdue<T extends OverdueCandidate>(loan: T, now: Date = new Date()) {
  return { ...loan, isOverdue: isLoanOverdue(loan, now), daysOverdue: daysOverdue(loan, now) }
}

type Builder = ReturnType<typeof db.from>
/** SQL equivalent of isLoanOverdue, applied to a query over the loans table. */
function overdueScope(query: Builder, now: Date) {
  return query
    .where('loans.status', 'approved')
    .whereNull('loans.returned_at')
    .whereNotNull('loans.due_at')
    .where('loans.due_at', '<', now)
}

const queries = new LibraryQueries()

export default class LoanService {
  async request(userId: number, bookId: number) {
    return db.transaction(async (trx) => {
      const book = await trx.from('books').where('id', bookId).forUpdate().first()
      if (!book) throw new LibraryError(404, 'Book not found')
      if (await this.hasOverdue(userId, trx)) throw new LibraryError(409, 'You have overdue loans')
      const existing = await trx
        .from('loans')
        .where({ user_id: userId, book_id: bookId })
        .whereIn('status', ['pending', 'approved'])
        .first()
      if (existing) throw new LibraryError(409, 'Active request already exists')
      const [id] = await trx
        .table('loans')
        .insert({ user_id: userId, book_id: bookId, status: 'pending' })
      return { id, status: 'pending' }
    })
  }
  async transition(id: number, target: 'approved' | 'rejected' | 'returned') {
    return db.transaction(async (trx) => {
      const initial = await trx.from('loans').where('id', id).first()
      if (!initial) throw new LibraryError(404, 'Loan not found')
      const book = await trx.from('books').where('id', initial.book_id).forUpdate().first()
      const loan = await trx.from('loans').where('id', id).forUpdate().first()
      if (!book || !loan) throw new LibraryError(404, 'Loan not found')
      if (loan.status !== (target === 'returned' ? 'approved' : 'pending'))
        throw new LibraryError(409, 'Invalid loan transition')
      if (target === 'approved') {
        const active = await trx
          .from('loans')
          .where({ book_id: book.id, status: 'approved' })
          .select('id')
          .forUpdate()
        if (active.length >= book.copies) throw new LibraryError(409, 'No copies available')
      }
      const dates =
        target === 'approved'
          ? { due_at: new Date(Date.now() + 14 * DAY_MS) }
          : target === 'returned'
            ? { returned_at: new Date() }
            : {}
      await trx
        .from('loans')
        .where('id', id)
        .update({ status: target, ...dates })
      return { id, status: target }
    })
  }
  /** Loan list (own history when userId is given) with computed isOverdue / daysOverdue. */
  async list(userId?: number) {
    const rows: OverdueCandidate[] = await queries.loans(userId)
    const now = new Date()
    return rows.map((row) => withOverdue(row, now))
  }
  /** Every overdue loan with its user, book and days late; most late first. */
  async overdue() {
    const now = new Date()
    const rows = await overdueScope(db.from('loans'), now)
      .join('users', 'users.id', 'loans.user_id')
      .join('books', 'books.id', 'loans.book_id')
      .select(
        'loans.id',
        'loans.status',
        'loans.due_at',
        'loans.returned_at',
        'loans.user_id',
        'users.full_name',
        'users.email',
        'loans.book_id',
        'books.title'
      )
      .orderBy('loans.due_at', 'asc')
      .limit(200)
    return rows.map((row) => ({
      id: row.id,
      user: { id: row.user_id, fullName: row.full_name, email: row.email },
      book: { id: row.book_id, title: row.title },
      dueAt: row.due_at,
      daysOverdue: daysOverdue(row, now),
    }))
  }
  async overdueCount() {
    const row = await overdueScope(db.from('loans'), new Date()).count('* as total').first()
    return Number(row?.total ?? 0)
  }
  async hasOverdue(userId: number, trx?: TransactionClientContract) {
    const query = (trx ?? db).from('loans').where('loans.user_id', userId)
    return Boolean(await overdueScope(query, new Date()).select('loans.id').first())
  }
}

import db from '@adonisjs/lucid/services/db'
export const DEFAULT_PER_PAGE = 20
export const MAX_PER_PAGE = 100
export interface BookListOptions {
  q?: string
  page?: number
  perPage?: number
}
export interface Paginated<T> {
  data: T[]
  meta: { total: number; page: number; perPage: number; lastPage: number }
}
// Escape LIKE wildcards so user input is matched literally.
const likePattern = (value: string) => `%${value.replace(/[\\%_]/g, (c) => `\\${c}`)}%`
export default class LibraryQueries {
  async books({ q, page = 1, perPage = DEFAULT_PER_PAGE }: BookListOptions = {}): Promise<
    Paginated<Record<string, unknown>>
  > {
    const size = Math.min(Math.max(Math.trunc(perPage), 1), MAX_PER_PAGE)
    const current = Math.max(Math.trunc(page), 1)
    const query = db.from('books')
    const term = q?.trim()
    if (term) {
      const pattern = likePattern(term)
      query.where((w) => w.where('title', 'like', pattern).orWhere('author', 'like', pattern))
    }
    // Secondary sort on id keeps pages stable when titles repeat.
    const result = await query.orderBy('title').orderBy('id').paginate(current, size)
    return {
      data: result.all(),
      meta: {
        total: Number(result.total),
        page: result.currentPage,
        perPage: result.perPage,
        lastPage: result.lastPage,
      },
    }
  }
  loans(userId?: number) {
    const q = db
      .from('loans')
      .join('books', 'books.id', 'loans.book_id')
      .select('loans.*', 'books.title')
      .orderBy('loans.id', 'desc')
      .limit(200)
    if (userId !== undefined) q.where('loans.user_id', userId)
    return q
  }
}

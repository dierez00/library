import { test } from '@japa/runner'
import { isLoanOverdue, daysOverdue, withOverdue } from '#services/loan_service'

const now = new Date('2026-12-05T12:00:00Z')
const hoursAgo = (h: number) => new Date(now.getTime() - h * 3_600_000)
const approved = (dueAt: Date | null) => ({ status: 'approved', due_at: dueAt, returned_at: null })

test.group('Overdue loans', () => {
  test('approved loan past due_at and not returned is overdue', ({ assert }) => {
    const loan = approved(hoursAgo(72))
    assert.isTrue(isLoanOverdue(loan, now))
    assert.equal(daysOverdue(loan, now), 3)
  })

  test('a loan overdue by a few hours counts as 1 day', ({ assert }) => {
    assert.equal(daysOverdue(approved(hoursAgo(2)), now), 1)
  })

  test('partial days are not rounded up (3 days and 1 hour = 3)', ({ assert }) => {
    assert.equal(daysOverdue(approved(hoursAgo(73)), now), 3)
  })

  test('due_at in the future is not overdue', ({ assert }) => {
    const loan = approved(hoursAgo(-24))
    assert.isFalse(isLoanOverdue(loan, now))
    assert.equal(daysOverdue(loan, now), 0)
  })

  test('returned loan is never overdue', ({ assert }) => {
    const loan = { status: 'approved', due_at: hoursAgo(72), returned_at: hoursAgo(1) }
    assert.isFalse(isLoanOverdue(loan, now))
  })

  test('only approved loans can be overdue', ({ assert }) => {
    for (const status of ['pending', 'rejected', 'returned']) {
      assert.isFalse(isLoanOverdue({ status, due_at: hoursAgo(72), returned_at: null }, now))
    }
  })

  test('approved loan without due_at is not overdue', ({ assert }) => {
    assert.isFalse(isLoanOverdue(approved(null), now))
  })

  test('accepts due_at as a string from the database driver', ({ assert }) => {
    const loan = { status: 'approved', due_at: hoursAgo(48).toISOString(), returned_at: null }
    assert.equal(daysOverdue(loan, now), 2)
  })

  test('withOverdue keeps the row and adds the computed fields', ({ assert }) => {
    const row = { id: 7, title: 'The Hobbit', ...approved(hoursAgo(49)) }
    assert.deepEqual(withOverdue(row, now), { ...row, isOverdue: true, daysOverdue: 2 })
  })
})

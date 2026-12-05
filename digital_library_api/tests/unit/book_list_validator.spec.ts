import { test } from '@japa/runner'
import { errors } from '@vinejs/vine'
import { bookListValidator } from '#validators/library'

test.group('bookListValidator', () => {
  test('accepts an empty query', async ({ assert }) => {
    assert.deepEqual(await bookListValidator.validate({}), {})
  })

  test('casts query-string values and trims q', async ({ assert }) => {
    const data = await bookListValidator.validate({ q: '  hobbit ', page: '2', perPage: '100' })
    assert.deepEqual(data, { q: 'hobbit', page: 2, perPage: 100 })
  })

  test('rejects invalid input #{$i}')
    .with([
      { page: '0' },
      { page: 'abc' },
      { page: '1.5' },
      { page: '10001' },
      { perPage: '0' },
      { perPage: '101' },
      { q: 'x'.repeat(101) },
    ])
    .run(async ({ assert }, input) => {
      await assert.rejects(() => bookListValidator.validate(input), errors.E_VALIDATION_ERROR)
    })
})

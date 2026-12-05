import { test } from '@japa/runner'
import db from '@adonisjs/lucid/services/db'
import User from '#models/user'
import Book from '#models/book'

test.group('API verification', (group) => {
  let admin: string
  let student: string
  let second: string
  let bookId: number
  let originalFetch: typeof fetch

  group.each.setup(async () => {
    if (process.env.NODE_ENV !== 'test' || process.env.DB_DATABASE !== 'digital_library_test') {
      throw new Error('Functional tests require the dedicated digital_library_test database')
    }
    await db.from('loans').delete()
    await db.from('auth_access_tokens').delete()
    await db.from('books').delete()
    await db.from('users').delete()
    originalFetch = globalThis.fetch
    globalThis.fetch = async () => new Response(JSON.stringify({ docs: [{ key: '/works/OL123W', title: 'The Hobbit', author_name: ['Tolkien'], cover_i: 42 }] }), { status: 200 })
    const users = []
    for (const name of ['admin', 'student', 'second']) {
      users.push(await User.create({ fullName: name, email: `${name}@verification.test`, password: 'Password123!' }))
    }
    await db.from('users').where('id', users[0].id).update({ role: 'admin' })
    admin = (await User.accessTokens.create(users[0])).value!.release()
    student = (await User.accessTokens.create(users[1])).value!.release()
    second = (await User.accessTokens.create(users[2])).value!.release()
    bookId = (await Book.create({ title: 'One copy', author: 'Author', copies: 1 })).id
    return async () => {
      globalThis.fetch = originalFetch
      await db.from('loans').delete()
      await db.from('auth_access_tokens').delete()
      await db.from('books').delete()
      await db.from('users').delete()
    }
  })

  test('login and profile', async ({ client, assert }) => {
    const login = await client.post('/api/auth/login').json({ email: 'student@verification.test', password: 'Password123!' })
    login.assertStatus(200)
    const profile = await client.get('/api/users/me').bearerToken(login.body().token)
    profile.assertStatus(200)
    assert.equal(profile.body().role, 'student')
  })
  test('student cannot create books or view all loans', async ({ client }) => {
    ;(await client.post('/api/books').bearerToken(student).json({ title: 'Book', author: 'Author', copies: 1 })).assertStatus(403)
    ;(await client.get('/api/loans').bearerToken(student)).assertStatus(403)
  })
  test('external search and duplicate import', async ({ client, assert }) => {
    const search = await client.get('/api/external-books/search').qs({ q: 'the hobbit' }).bearerToken(student)
    search.assertStatus(200)
    assert.equal(search.body()[0].title, 'The Hobbit')
    const payload = { key: '/works/OL123W', copies: 1 }
    ;(await client.post('/api/books/import').bearerToken(admin).json(payload)).assertStatus(201)
    ;(await client.post('/api/books/import').bearerToken(admin).json(payload)).assertStatus(409)
  })
  test('duplicate request, inventory and return', async ({ client }) => {
    const first = await client.post('/api/loans').bearerToken(student).json({ bookId })
    first.assertStatus(201)
    ;(await client.post('/api/loans').bearerToken(student).json({ bookId })).assertStatus(409)
    const other = await client.post('/api/loans').bearerToken(second).json({ bookId })
    other.assertStatus(201)
    ;(await client.patch(`/api/loans/${first.body().id}/approve`).bearerToken(admin)).assertStatus(200)
    ;(await client.patch(`/api/loans/${other.body().id}/approve`).bearerToken(admin)).assertStatus(409)
    ;(await client.post(`/api/loans/${first.body().id}/return`).bearerToken(admin)).assertStatus(200)
    ;(await client.patch(`/api/loans/${other.body().id}/approve`).bearerToken(admin)).assertStatus(200)
  })
  test('logout revokes token', async ({ client }) => {
    ;(await client.post('/api/auth/logout').bearerToken(student)).assertStatus(204)
    ;(await client.get('/api/users/me').bearerToken(student)).assertStatus(401)
  })
})

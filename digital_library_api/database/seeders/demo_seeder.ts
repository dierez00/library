import { BaseSeeder } from '@adonisjs/lucid/seeders'
import User from '#models/user'
import Book from '#models/book'
import db from '@adonisjs/lucid/services/db'
export default class extends BaseSeeder {
  async run() {
    if (process.env.NODE_ENV === 'production')
      throw new Error('Demo seeding forbidden in production')
    const admin = await User.firstOrCreate(
      { email: 'admin@library.test' },
      { fullName: 'Demo Admin', password: 'DemoAdmin123!' }
    )
    await db.from('users').where('id', admin.id).update({ role: 'admin' })
    await User.firstOrCreate(
      { email: 'student@library.test' },
      { fullName: 'Demo Student', password: 'DemoStudent123!' }
    )
    await Book.firstOrCreate({ title: 'The Hobbit' }, { author: 'J. R. R. Tolkien', copies: 3 })
    await Book.fetchOrCreateMany('title', demoBooks)
  }
}

/**
 * Fictional catalog for testing search and pagination.
 * With the default perPage (20), `q=hobbit` matches 24 books: The Hobbit,
 * 22 series volumes (title match) and one book whose author matches,
 * so page 2 holds 4 results.
 */
const series = Array.from({ length: 22 }, (_, i) => ({
  title: `Tales from Hobbit Hollow, Vol. ${String(i + 1).padStart(2, '0')}`,
  author: 'Ada Brightwater',
  copies: (i % 4) + 1,
}))
const standalone = [
  { title: 'A Field Guide to Burrow Architecture', author: 'Perry Hobbitson', copies: 2 },
  { title: 'Lanterns over Saltmarsh', author: 'Corin Vale', copies: 3 },
  { title: 'The Clockmaker of Wren Street', author: 'Elsie Thornbury', copies: 1 },
  { title: 'Seven Bridges to Nowhere', author: 'Tobias Merrow', copies: 4 },
  { title: 'An Atlas of Quiet Islands', author: 'Mina Calder', copies: 2 },
  { title: 'The Glass Orchard', author: 'Rowan Ashdown', copies: 5 },
  { title: 'Notes from the Copper Library', author: 'Imogen Petrel', copies: 1 },
  { title: 'Under the Cinder Moon', author: 'Felix Harrowgate', copies: 3 },
  { title: 'The Last Cartographer', author: 'Juniper Holloway', copies: 2 },
  { title: 'Paper Ships and Iron Tides', author: 'Corin Vale', copies: 4 },
  { title: 'Whispers in the Archive', author: 'Imogen Petrel', copies: 1 },
  { title: "The Beekeeper's Almanac", author: 'Hazel Pennywhistle', copies: 2 },
  { title: 'Northbound Light', author: 'Tobias Merrow', copies: 3 },
  { title: 'Gardens of the Sunken City', author: 'Mina Calder', copies: 2 },
]
const demoBooks = [...series, ...standalone]

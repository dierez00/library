import { BaseSchema } from '@adonisjs/lucid/schema'
export default class extends BaseSchema {
  protected tableName = 'books'
  async up() {
    this.schema.alterTable(this.tableName, (t) => {
      t.index(['title'], 'books_title_index')
      t.index(['author'], 'books_author_index')
    })
  }
  async down() {
    this.schema.alterTable(this.tableName, (t) => {
      t.dropIndex(['title'], 'books_title_index')
      t.dropIndex(['author'], 'books_author_index')
    })
  }
}

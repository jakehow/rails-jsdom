"use strict"

const path = require("node:path")
const { test, beforeEach } = require("node:test")
const assert = require("node:assert/strict")
const { SETUP, connect, clear } = require("./support")

const runner = connect()
const javascript = path.join(SETUP.root, "app/javascript")

beforeEach(() => clear(runner))

test("a page that imports a pin whose file is not in the asset load path fails, naming the pin and its file", async () => {
  await runner.run({ ...SETUP, entry: path.join(javascript, "missing_pin.js"), modules: { ...SETUP.modules, "lib/pele": null }, missing: { "lib/pele": "pele_block.js" } })

  await assert.rejects(runner.load("<p>Page</p>"), /RailsJsdom: pin "lib\/pele" points to "pele_block\.js", which is not in the asset load path/)
})

test("a dynamic import of a pin whose file is not in the asset load path fails only when it runs, naming the pin and its file", async () => {
  await runner.run({ ...SETUP, entry: path.join(javascript, "lazy_missing_pin.js"), modules: { ...SETUP.modules, pele: null }, missing: { pele: "pele.js" } })
  await runner.load("<p>Page</p>")

  assert.match(await runner.evaluate("window.MissingPinError"), /^RailsJsdom: pin "pele" points to "pele\.js", which is not in the asset load path/)
})

test("a pin whose file is not in the asset load path resolves to the file of its name in a pin directory, as importmap-rails maps it", async () => {
  await runner.run({ ...SETUP, modules: { ...SETUP.modules, application: path.join(javascript, "application.js"), "lib/greeting": null }, missing: { "lib/greeting": "old_greeting.js" } })
  await runner.load("<p>Page</p>")

  assert.equal(await runner.evaluate("window.Current.greeting"), "Hello, the app entry")
})

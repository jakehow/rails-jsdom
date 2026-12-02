"use strict"

const path = require("node:path")
const { test, before, beforeEach } = require("node:test")
const assert = require("node:assert/strict")
const { HOST, SETUP, connect, clear } = require("./support")

const runner = connect()
const WRITE = "const write = text => { document.getElementById('out').textContent = text }"
const page = script => `<p id="out">waiting</p><script>${WRITE}; ${script}</script>`
const written = async () => (await runner.snapshot()).html.match(/<p id="out">(.*?)<\/p>/)[1]

before(() => runner.run({ ...SETUP, page_setup: path.join(__dirname, "fixtures", "page_setup.mjs") }))
beforeEach(() => clear(runner))

test("the page_setup function runs on every page, before the page's own scripts", async () => {
  await runner.load(page("write(window.setUpBy)"))

  assert.equal(await written(), "page_setup")
})

test("an action waits for work the page_setup function tracks", async () => {
  await runner.load(page("slowAnswer().then(write)"))

  assert.equal(await written(), "answered outside the page")
})

test("the session map lasts across the pages of a session", async () => {
  await runner.load("<p>One</p>")
  await runner.load(page("write(pagesThisSession)"))

  assert.equal(await written(), "2")
})

test("each session has its own map", async () => {
  await runner.load("<p>One</p>")
  await runner.run({ command: "session", name: "other" })
  await runner.load(page("write(pagesThisSession)"))

  assert.equal(await written(), "1")
})

test("reset clears the session map", async () => {
  await runner.load("<p>One</p>")
  await runner.run({ command: "reset" })
  await runner.load(page("write(pagesThisSession)"))

  assert.equal(await written(), "1")
})

test("the function page_setup returns runs when its page is replaced", async () => {
  await runner.load("<p>One</p>")
  const before = await runner.evaluate("closedPages()")
  await runner.load("<p>Two</p>")

  assert.equal(await runner.evaluate("closedPages()"), before + 1)
})

test("the function page_setup returns runs when reset closes its page", async () => {
  await runner.load("<p>One</p>")
  const before = await runner.evaluate("closedPages()")
  await runner.run({ command: "reset" })
  await runner.load("<p>Two</p>")

  assert.equal(await runner.evaluate("closedPages()"), before + 1)
})

test("an error in the page_setup function fails the load", async () => {
  await assert.rejects(runner.load("<p>Page</p>", `${HOST}/broken`), /page_setup failed/)
})

test("a notify from a thread that page_setup started wakes a timed wait", async () => {
  await runner.load(page("const cells = new Int32Array(new SharedArrayBuffer(4)); Atomics.waitAsync(cells, 0, 0, 500).value.then(write); notifyFromThread(cells)"))

  assert.equal(await written(), "ok")
})

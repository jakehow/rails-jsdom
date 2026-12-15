"use strict"

const fs = require("node:fs")
const path = require("node:path")
const { test, before, beforeEach } = require("node:test")
const assert = require("node:assert/strict")
const { JSDOM } = require("jsdom")
const library = path.dirname(require.resolve("jsdom"))
const { implForWrapper } = require(["generated/idl/webidl2js-api.js", "generated/idl/utils.js"].map(name => path.join(library, name)).find(file => fs.existsSync(file)))
const { connect, prepare, clear } = require("./support")

const runner = connect()
const WRITE = "const write = text => { document.getElementById('out').textContent = text }"
const CELLS = "const cells = new Int32Array(new SharedArrayBuffer(8))"
const page = script => `<p id="out">waiting</p><script>${WRITE}; ${script}</script>`
const written = async () => (await runner.snapshot()).html.match(/<p id="out">(.*?)<\/p>/)[1]

before(() => prepare(runner))
beforeEach(() => clear(runner))

test("jsdom queues its tasks through the document's _queueATask, outside the page's timers", () => {
  const { window } = new JSDOM("")

  assert.equal(typeof implForWrapper(window.document)._queueATask, "function")
})

test("an action waits for a chain of window messages", async () => {
  await runner.load(page("let count = 0; addEventListener('message', () => { count += 1; count < 500 ? postMessage('next', '*') : write(`received ${count}`) }); postMessage('next', '*')"))

  assert.equal(await written(), "received 500")
})

test("an action waits for a chain of file reads", async () => {
  await runner.load(page("let count = 0; const read = () => { const reader = new FileReader(); reader.onloadend = () => { count += 1; count < 50 ? read() : write(`read ${count}`) }; reader.readAsText(new Blob(['x'])) }; read()"))

  assert.equal(await written(), "read 50")
})

test("a page that posts messages to itself without end does not settle", async () => {
  await assert.rejects(runner.load("<script>addEventListener('message', () => postMessage('again', '*')); postMessage('again', '*')</script>"), /RailsJsdom: the page did not settle/)
})

test("an Atomics.waitAsync timeout runs on the virtual clock", async () => {
  await runner.load(page(`${CELLS}; Atomics.waitAsync(cells, 0, 0, 50).value.then(result => write(result + ' at ' + performance.now()))`))

  assert.equal(await written(), "timed-out at 50")
})

test("Atomics.waitAsync answers at once for another value or no timeout, as in browsers", async () => {
  await runner.load("<p>Page</p>")
  const result = await runner.evaluate(`(() => { ${CELLS}; return [Atomics.waitAsync(cells, 0, 1, 50), Atomics.waitAsync(cells, 0, 0, 0)] })()`)

  assert.deepEqual(result, [{ async: false, value: "not-equal" }, { async: false, value: "timed-out" }])
})

test("a notify wakes a timed wait and cancels its timeout", async () => {
  await runner.load(page(`${CELLS}; Atomics.waitAsync(cells, 0, 0, 500).value.then(result => write(result + ' at ' + performance.now())); Atomics.notify(cells, 0)`))

  assert.equal(await written(), "ok at 0")
})

test("a notify wakes a wait without a timeout", async () => {
  await runner.load(page(`${CELLS}; Atomics.waitAsync(cells, 0, 0).value.then(result => write(count + ' woken, ' + result)); const count = Atomics.notify(cells, 0)`))

  assert.equal(await written(), "1 woken, ok")
})

test("a notify wakes as many waits as its count, oldest first, and counts them", async () => {
  await runner.load(page(`${CELLS}; const woken = []; for (const name of ['first', 'second', 'third']) Atomics.waitAsync(cells, 0, 0, 500).value.then(result => woken.push(name + ' ' + result)); const count = Atomics.notify(cells, 0, 2); setTimeout(() => write(count + ': ' + woken.join(', ')), 100)`))

  assert.equal(await written(), "2: first ok, second ok")
})

test("a notify does not count a wait that timed out, and wakes the next one", async () => {
  await runner.load(page(`${CELLS}; Atomics.waitAsync(cells, 0, 0, 10); setTimeout(() => { Atomics.waitAsync(cells, 0, 0, 500).value.then(result => write(count + ' woken, ' + result)); const count = Atomics.notify(cells, 0, 1) }, 20)`))

  assert.equal(await written(), "1 woken, ok")
})

test("a notify wakes only the waits at its index", async () => {
  await runner.load(page(`${CELLS}; Atomics.waitAsync(cells, 1, 0, 50).value.then(result => write(count + ' woken, ' + result)); const count = Atomics.notify(cells, 0)`))

  assert.equal(await written(), "0 woken, timed-out")
})

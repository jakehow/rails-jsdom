import { Worker } from "node:worker_threads"

const NOTIFY = "const { workerData } = require(\"node:worker_threads\"); Atomics.notify(workerData, 0)"
let closed = 0

export default function pageSetup(window, { track, session }) {
  if (window.location.pathname === "/broken") throw new Error("page_setup failed")
  session.set("pages", (session.get("pages") ?? 0) + 1)
  window.setUpBy = "page_setup"
  window.pagesThisSession = session.get("pages")
  window.closedPages = () => closed
  window.slowAnswer = () => track(new Promise(resolve => setTimeout(() => resolve("answered outside the page"), 20)))
  window.notifyFromThread = cells => track(new Promise(resolve => new Worker(NOTIFY, { eval: true, workerData: cells }).on("exit", resolve)))
  return () => { closed += 1 }
}

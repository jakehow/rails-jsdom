export default function pageSetup(window, { track }) {
  window.greetFromNode = name => track(new Promise(resolve => setTimeout(() => resolve(`Hello ${name}, from Node`), 20)))
}

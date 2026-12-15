# Changelog

## 0.5.1 (2026-12-15)

### Fixed

- With jsdom 31.3, every visit failed with "Cannot find module 'jsdom/lib/generated/idl/utils.js'", because jsdom renamed that file. jsdom 31.0 to 31.3 now work.
- A test run no longer hangs after its last test when a test that forks shares a process with an interaction test. The `debug` gem then waits at exit for child processes, and the Node process was one that ended only with the test process. Node now stops when the tests are done, in each parallel worker, in Minitest and in RSpec.
- `send_keys :space` and `send_keys :enter` on a focused file field open the file chooser, as in a browser, so `attach_file(path) { send_keys :space }` works.
- Pages receive broadcasts on Rails `main`, which sends them to the cable socket already encoded, with `raw_transmit`. Released Rails is not affected.

## 0.5.0 (2026-12-04)

### Added

- RSpec. `require "rails_jsdom/rspec"` after `rspec/rails` makes specs in `spec/interactions`, and specs with `type: :interaction`, interaction specs. They have the `have_text`, `have_content`, `have_selector`, `have_css`, `have_field`, `have_checked_field`, `have_unchecked_field`, `have_button`, `have_link`, `have_select`, `have_current_path` and `have_title` matchers and a `have_no_` form of each, and the matchers combine with `and` and `or`. The install generator sets up an app that has `spec/rails_helper.rb` and no `test/test_helper.rb`.
- `find_by_id(id)` finds an element by its id.
- `has_select?` and `has_no_select?` check for a select box, with `selected:` and `options:`.
- `has_title?`, `has_no_title?`, `assert_title` and `assert_no_title` take `exact: true`.
- `visible: :visible` means the same as `visible: true`.
- A button with `commandfor` and a `command` of `show-modal`, `close` or `request-close` opens or closes its `<dialog>`, as in a browser. jsdom does not do this.

### Fixed

- An app with no `config/cable.yml` no longer fails in the setup of every test.

## 0.4.0 (2026-12-03)

### Added

- `RailsJsdom.page_setup` names a module of the app that Node calls for every page, before the page's scripts, as `pageSetup(window, { track, session })`. It gives pages an object that only Node can make, such as a class Node has and jsdom lacks. `track(promise)` makes actions wait for the promise, `session` is a `Map` that lasts for the pages of one session in one test, and a function the module returns runs when the page closes.
- Pages get `structuredClone` and `crypto.subtle` from Node, as they get `Headers`, `Request` and `Response`. Actions wait for `crypto.subtle` calls, and their results use the page's own `ArrayBuffer`.
- The README describes how an app adds a browser API that jsdom lacks. A fake in plain JavaScript, such as fake-indexeddb, goes into the page through `inject` in `esbuild_config`. rails-jsdom installs no fakes.

### Changed

- A page that posts messages to itself without end fails the action with `RailsJsdom: the page did not settle`. Before, the action returned and the page kept looping behind later commands.

### Fixed

- Actions wait for the tasks jsdom queues for a page: `window.postMessage`, `FileReader` reads, and storage, `hashchange`, `popstate` and `selectionchange` events. jsdom runs them on a Node timer outside the page's clock, so an action could return before a chain of them finished.
- An `Atomics.waitAsync` timeout runs on the virtual clock, so a timed wait no longer takes real time. A notify still wakes the wait, a notify from the page does not count waits that have timed out, and a wait that is woken cancels its timeout.

## 0.3.1 (2026-11-30)

### Fixed

- Importing an importmap pin whose file is not in the asset load path, such as `pin "blocks/pele", to: "pele_block.js"` before `pele_block.js` exists or is built, fails with an error that names the pin and its file, when the import runs, as in a browser. Before, building the bundle failed with a path nobody wrote, such as `Cannot read file: app/javascript/blocks/pele.js` when a `pin_all_from` directory shared the pin's prefix, and a dynamic import of it failed with no word of the pin. A file of the pin's name in a `pin_all_from` directory is still used instead, as importmap-rails maps it.

## 0.3.0 (2026-11-28)

### Added

- Apps that bundle their JavaScript (esbuild, Bun, Vite, webpack) instead of using importmap. `RailsJsdom.entry` names the app's entry module, which runs on every page in place of the importmap's `application` module; bare `import()` calls in it are bundled from `node_modules`.
- `RailsJsdom.register_controllers = false` leaves Stimulus controller registration to the app's own JavaScript, so a controller its entry registers does not connect twice. Errors from every Stimulus application on the page still fail the action.
- `RailsJsdom.esbuild_config` names a module of the app that receives the esbuild build options and returns them, for plugins, loaders and defines that bundler-specific syntax needs.
- An app without importmap configured gets no pins instead of an error.
- `RailsJsdom.hidden_selectors` names selectors the app's stylesheets always hide, such as a `.hide` utility class. Assertions, finders and visible text treat matching elements, and their descendants, as hidden.
- `header(name, value)` sends a header, such as a phone's `User-Agent`, with every request Rails receives from the test from then on, including the requests its pages make. A request that sets the header itself keeps its own value.

### Changed

- An action whose locator matches several elements acts on the one that is visible and enabled, as Capybara does, instead of failing as ambiguous. A disabled search box beside the live one, or a hidden copy of a button, no longer gets in the way. When no match is visible and enabled, the action behaves as before: a hidden file field is still attached to, and a disabled button still fails with "is disabled".
- An action whose every match is hidden fails with "unable to find … every match is hidden", as a click on something the user cannot see fails in a browser. A hidden file field is the exception: `attach_file` still attaches to it.
- `within` scopes to the one visible match when hidden elements share its selector, as Capybara does, instead of failing as ambiguous. A selector that matches only hidden elements still scopes to the one it matches.

### Fixed

- Opening a cable connection closes the response body of the request it makes to the app, so the Rails executor completes. It was left running on the test's thread until the next request, so a test that followed without making one ran inside it: jobs a commit enqueued were held back, and `Current` kept the earlier test's values.
- A `<dialog>`'s `returnValue` starts as `""` and holds the value it was closed with as a string, as in browsers. jsdom left it undefined, so code that checks for an empty return value to tell a dismissal from a choice saw a choice.
- The page's visible text includes elements a script appends to the root element after `<body>`, which browsers render, such as a fragment Turbo appends when it renders a stream message. Only `<body>` was read before. `<head>` is still left out.
- Escape cancels the topmost modal `<dialog>`, including one inside a shadow root such as a Web Awesome dialog's: it fires a cancelable `cancel` event and closes the dialog unless that event is prevented, as browsers do. jsdom has no close watcher, so Escape left modals open.
- A script that navigates with `location.href =`, `location.assign`, `location.replace` or `location.reload` loads the page Rails answers with, as a link would. jsdom reported "Not implemented: navigation to another Document", which failed the action; Turbo uses `location.href` for the full reload it does when a visit's tracked assets change. Fragment and non-HTTP locations stay in the document.
- `fill_in` and typed keys set a field's value through the browser's own `value` setter, so a page that installs its own setter on the field to track changes, as React does for controlled inputs, sees the change and runs its `onChange`. React ignored values set by `fill_in` before.
- `contentEditable` reflects the `contenteditable` attribute (`"true"`, `"false"`, `"plaintext-only"` or `"inherit"`), and setting it makes an element editable or not. jsdom left it undefined, so libraries that check it before binding to an editor, such as Tribute on a Trix editor, threw.
- A label's `for` names every field with that id, as in Capybara, so a field still matches its label when a hidden input earlier in the page shares the id, as Rails form builders sometimes render. jsdom's `label.control` resolved to the hidden input, which is not labelable, so the field was not found.
- Inline event handler attributes such as `onchange` keep working on elements adopted from a parsed document, which is how Turbo renders the pages it visits. jsdom dropped them, so after the first Turbo visit an inline handler never ran.
- Enter in a field submits through the first submit button its form owns. A button inside the form that belongs to another form through its `form` attribute is skipped, as browsers do, instead of being clicked.
- Requests a page makes to its own origin (fetch, XMLHttpRequest, form submissions, Turbo visits) send the page's URL, without its fragment, as `Referer`, as browsers do. `redirect_back` and `request.referer` saw nothing before. A request that sets its own `Referer` keeps it.
- A submit button's `formMethod` property reflects its `formmethod` attribute, as browsers do. jsdom left it undefined, so turbo-rails sent a `formmethod="delete"` button's form as the form's own method instead.
- A field named by two labels, such as a visible label and a hidden copy for another layout, is one match for `fill_in` and the other field helpers instead of an ambiguous two.

## 0.2.1 (2026-11-14)

### Fixed

- A redirect after a page fetch keeps the request's headers, except the ones that describe its body, as in a browser. A form in a Turbo Frame that redirects after saving is still a frame request, so Rails renders the frame layout (#7).

## 0.2.0 (2026-11-14)

### Breaking changes

- Requires Rails 8.1 or later (Action Cable and Action Pack 8.1). Earlier versions are end of life.
- Requires jsdom 31 and Node.js 22.22.2+, 24.15+ or 26+. The installer now adds `jsdom` `^31.0.0`; change `package.json` in apps installed with 0.1.0.
- Ruby's time is frozen at the start of each interaction test, and pages share that clock. Code that reads the real time during a test now sees the test's clock.
- An error in connection or channel code that no `rescue_from` handles now fails the test.
- A broadcast from a thread other than the test's now fails the test.
- The installer no longer checks the test environment's Action Cable adapter. Each test installs its own.

### Added

- Your importmap's `application` module runs on every page, as in a browser, so its initializers and globals are there.
- Controllers register on your app's `window.Stimulus` when it sets one, and connect after the page's scripts, one per task, in file order, as with `stimulus-loading`.
- Action Cable over the page's own `WebSocket`, in process. The connection goes through your app with the test session's cookies, and your connection and channels run as in production, including `periodically`, `rescue_from`, `unsubscribed` and remote disconnects.
- Action Cable is deterministic: every message is ready before the call that caused it returns, and `assert_broadcasts` and `assert_broadcast_on` keep working.
- One virtual clock for Ruby and every page. The page's `Date` and `performance.now()` follow it, `travel` and `travel_to` move the pages, and Action Cable's heartbeat and `periodically` timers run on it.
- `XMLHttpRequest` answered by Rails, including upload progress and `Blob` bodies, so Active Storage direct uploads work.
- `attach_file` with a block answers a file chooser that a script opens.
- Typing into a contenteditable with `send_keys`, through `beforeinput` and `input` at the caret.
- `localStorage` and `sessionStorage` last across page loads in a session.
- `stub_layout`, which gives the elements a test needs a box instead of 0x0.
- A page that waits forever for a real measurement fails with an error that says so and suggests `stub_layout`.
- `RailsJsdom.command_timeout` (default 30 seconds): a page that never answers fails the command instead of hanging.
- As in system tests: `id:` and `class:` filters, finders without a selector, `click_on`, `click_link` and `click_button` without a locator, buttons found by `name`, Selenium's key names (`:arrow_down`, `:return` and the rest), and arguments to `evaluate_script` and `execute_script`, also on an element.
- `wait:` and `make_visible:` raise an error that says to remove them.
- Browser APIs for controllers: form-associated custom elements, `DataTransfer` and `ClipboardEvent`, `Range` client rects, the Fullscreen API, element scrolling, `checkVisibility` and `MessageChannel`. The page behaves as a desktop browser without touch.
- Instructions for coding agents and the runtime protocol, published as Markdown.
- [Results on 37signals' open-source apps](docs/reference_apps.md): the same tests ran 1.8x to 16.5x faster than as system tests.
- CI also runs against edge Rails.

### Changed

- Pages settle faster.
- A stylesheet that jsdom cannot parse no longer fails the page.
- The page's URL is the URL that was requested, even when middleware rewrites the path into `SCRIPT_NAME`.
- Stylesheet `<link>` elements and images fire `load` without being fetched, so Turbo merges a new page's head.
- A dynamic `import()` of a module your importmap does not pin fails when the page runs it, as in a browser, instead of failing the bundle.

### Fixed

- Turbo Frames load. They needed `CSS.escape` (#1), which jsdom 31 now provides.
- The installer works when npm prints warnings with its version.
- Backspace after a line break in a contenteditable deletes the typed text.
- On Rails 8.1, a page's cable connection no longer builds an unused WebSocket driver, so no `websocket-driver` files load in the middle of a test (#4).
- `send_keys` takes no real time, and settling counts only progress, so a slow machine no longer fails a test with "the page did not settle". An action that waits for something that never arrives now fails at `RailsJsdom.command_timeout` (#5).

## 0.1.0 (2026-11-12)

- First release.
- `bin/rails generate rails_jsdom:install` sets an app up: it requires the library, creates `test/interactions`, adds jsdom and esbuild to `package.json` and installs them, ignores `node_modules`, and checks the ActionCable test adapter. It pins jsdom and esbuild to a major version and sets `min-release-age=7` in `.npmrc`, warning when npm is too old to honour it.
- `RailsJsdom::TestCase`: interaction tests on `ActionDispatch::IntegrationTest` with the system test methods: navigation (`visit`, `refresh`, `go_back`, `go_forward`, `using_session`), actions (`click_on`, `click_link`, `click_button`, `fill_in`, `check`, `uncheck`, `choose`, `select`, `unselect`, `attach_file`, `send_keys`, `hover`, `double_click`, `right_click`), scoping (`within`, `within_fieldset`, `within_table`), finders and elements (`find`, `all`, `first`, `find_field`, `find_button`, `find_link`, `page`), dialogs (`accept_alert`, `accept_confirm`, `dismiss_confirm`, `accept_prompt`, `dismiss_prompt`), scripts (`evaluate_script`, `execute_script`), and the `assert_*` and `has_*?` assertions for text, selectors, fields, buttons, links, the current path and the title. Plus `click`, `mount_partial`, `mount_html`, `stub_fetch` and `page_text`. `assert_dom` and `assert_select` read the live page.
- One persistent Node + jsdom process per test worker; Stimulus controllers bundled once per process with esbuild from your importmap.
- Page `fetch`, Turbo Drive visits and Turbo form submissions are answered by Rails in-process, in the test's session, following redirects.
- Turbo Stream responses and Turbo Stream broadcasts (`turbo_stream_from`, `broadcast_*`, `broadcast_*_later` performed by the test) reach the page.
- Deterministic settling on a virtual clock; page errors, unhandled rejections and unexpected alert, confirm and prompt dialogs fail the test.
- Node output and page console messages are written to `Rails.logger`, prefixed with `[rails_jsdom]`.
- If Rails raises while answering a page fetch, the exception fails the test and the next command starts a fresh Node process.

import ael
import ael.impl
import ael.ref

# 現時点のコード（Laravel Rust 公式スターター）だけを記述する。
# XQ の機能は、実装するときに OpenSpec の変更とあわせて追加する。

ael.Requirement("browser_welcome_page") {
    title = "Browser welcome page"
    statement = "Visitors can open the site root in a browser and receive the rendered welcome page."
}

ael.Constraint("rust_and_typescript_only") {
    category = "policy"
    title = "Rust and TypeScript only"
    statement = "The project writes application code only in Rust and TypeScript, with Rust compiled to WebAssembly where performance requires it."
    scope = [ref.component("server"), ref.component("web_ui")]
}

ael.Component("server") {
    runtime = "laravel_rust_http_server"
    title = "Laravel Rust server"
    statement = "Serves the web and API routes, runs console commands and owns the PostgreSQL migrations."
    satisfies = [ref.requirement("browser_welcome_page")]
}

ael.Component("web_ui") {
    runtime = "browser"
    title = "Inertia React interface"
    statement = "Renders the React pages that the server names in its Inertia responses."
    satisfies = [ref.requirement("browser_welcome_page")]
}

ael.Operation(ref.component("server"), "show_welcome") {
    title = "Show welcome page"
    statement = "Answers a request for the site root with the Welcome Inertia page."
    satisfies = [ref.requirement("browser_welcome_page")]
}

ael.Decision("laravel_rust_backend") {
    title = "Laravel Rust backend"
    statement = "The backend uses the Laravel for Rust framework with its Inertia and React starter."
    rationale = "The XQ proposal points toward a Rust backend, and the starter provides an Inertia React frontend for it."
    motivated_by = [ref.constraint("rust_and_typescript_only")]
    governs = [ref.component("server"), ref.component("web_ui")]
}

impl.Bind(ref.component("server")) {
    owns = [impl.glob("src/**"), impl.glob("database/**"), impl.glob("build.rs")]
    code = [impl.symbol("app::configure")]
}

impl.Bind(ref.component("web_ui")) {
    owns = [impl.glob("resources/js/**")]
}

impl.Bind(ref.component("server").operation("show_welcome")) {
    code = [impl.symbol("welcome::show")]
    verified_by = [impl.symbol("welcome::the_welcome_page_renders", purpose = "Requests the site root and asserts a successful response.")]
    unverified = [impl.Gap { reason = "The test does not check which Inertia page the response names." }]
}

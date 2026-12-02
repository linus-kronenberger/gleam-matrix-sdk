import envoy
import gleam/erlang/process
import gleam/http
import gleam/result
import matrix/error
import mist
import wisp.{type Request, type Response}
import wisp/wisp_mist

fn middleware(req: Request, handler: fn(Request) -> Response) -> Response {
  use <- wisp.log_request(req)
  use <- wisp.rescue_crashes
  use req <- wisp.handle_head(req)
  use req <- wisp.csrf_known_header_protection(req)

  handler(req)
}

fn health_handler(req: Request) -> Response {
  case req.method {
    http.Get -> wisp.json_body(wisp.ok(), "{}")
    _ -> method_not_allowed(req)
  }
}

/// Router der Matrix-Client-Server-API unter `/_matrix/client/...`. Grundlage
/// für die folgenden Endpunkte (Discovery, Login, Räume, Sync)
fn client_server_api(req: Request, segments: List(String)) -> Response {
  case segments {
    ["v1", "health"] -> health_handler(req)
    _ -> error.unrecognized(req.path)
  }
}

pub fn handler(req: Request) -> Response {
  use req <- middleware(req)

  case wisp.path_segments(req) {
    ["_matrix", "client", ..segments] -> client_server_api(req, segments)
    _ -> error.unrecognized(req.path)
  }
}

/// Hilfsfunktion für Handler: gibt 405 mit der konkreten HTTP-Methode zurück.
pub fn method_not_allowed(req: Request) -> Response {
  error.method_not_allowed(http.method_to_string(req.method))
}

pub fn main() -> Nil {
  wisp.configure_logger()

  let secret =
    result.unwrap(envoy.get("SECRET_KEY_BASE"), "wisp_secret_fallback")

  let assert Ok(_) =
    wisp_mist.handler(handler, secret)
    |> mist.new
    |> mist.port(8080)
    |> mist.start

  process.sleep_forever()
}

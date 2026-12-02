import envoy
import gleam/erlang/process
import gleam/json.{type Json}
import gleam/result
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

/// Sendet einen JSON-Body mit dem übergebenen Statuscode
fn json_response(status: Int, body: Json) -> Response {
  wisp.json_body(wisp.response(status), json.to_string(body))
}

/// Standardisierte Fehlerantwort gemäß der Matrix-Client-Server-API
fn matrix_error(status: Int, errcode: String, error: String) -> Response {
  json_response(
    status,
    json.object([
      #("errcode", json.string(errcode)),
      #("error", json.string(error)),
    ]),
  )
}

/// Antwort für unbekannte oder noch nicht implementierte Routen
fn unrecognized() -> Response {
  matrix_error(404, "M_UNRECOGNIZED", "Unrecognized request")
}

/// Router der Matrix-Client-Server-API unter `/_matrix/client/...`. Grundlage
/// für die folgenden Endpunkte (Discovery, Login, Räume, Sync)
fn client_server_api(segments: List(String)) -> Response {
  case segments {
    _ -> unrecognized()
  }
}

pub fn handler(req: Request) -> Response {
  use req <- middleware(req)

  case wisp.path_segments(req) {
    ["_matrix", "client", ..segments] -> client_server_api(segments)
    _ -> unrecognized()
  }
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

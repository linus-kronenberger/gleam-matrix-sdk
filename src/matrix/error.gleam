import gleam/json.{type Json}
import wisp.{type Response}

/// Alle standardisierten Fehlercodes der Matrix-Client-Server-API
pub type ErrorCode {
  MForbidden
  MUnknownToken
  MMissingToken
  MBadJson
  MNotJson
  MNotFound
  MLimitExceeded
  MUnknown
  MUnrecognized
}

fn error_code_string(code: ErrorCode) -> String {
  case code {
    MForbidden -> "M_FORBIDDEN"
    MUnknownToken -> "M_UNKNOWN_TOKEN"
    MMissingToken -> "M_MISSING_TOKEN"
    MBadJson -> "M_BAD_JSON"
    MNotJson -> "M_NOT_JSON"
    MNotFound -> "M_NOT_FOUND"
    MLimitExceeded -> "M_LIMIT_EXCEEDED"
    MUnknown -> "M_UNKNOWN"
    MUnrecognized -> "M_UNRECOGNIZED"
  }
}

fn json_response(status: Int, body: Json) -> Response {
  wisp.json_body(wisp.response(status), json.to_string(body))
}

/// Standardisierte Fehlerantwort gemäß der Matrix-Client-Server-API
pub fn matrix_error(status: Int, code: ErrorCode, message: String) -> Response {
  json_response(
    status,
    json.object([
      #("errcode", json.string(error_code_string(code))),
      #("error", json.string(message)),
    ]),
  )
}

/// 404 für unbekannte oder noch nicht implementierte Routen (M_UNRECOGNIZED).
/// path ist der angeforderte Pfad, z. B. "/_matrix/client/unbekannt".
pub fn unrecognized(path: String) -> Response {
  matrix_error(404, MUnrecognized, "Unrecognized request: " <> path)
}

/// 405 für nicht unterstützte HTTP-Methoden auf bekannten Routen.
/// method ist die verwendete HTTP-Methode, z. B. "DELETE".
pub fn method_not_allowed(method: String) -> Response {
  matrix_error(405, MUnrecognized, "Method not allowed: " <> method)
}

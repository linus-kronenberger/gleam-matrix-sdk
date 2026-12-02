import gleam/http
import gleeunit
import matrix/error
import server
import wisp/simulate

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn todo_prototype_removed_test() {
  let response = server.handler(simulate.request(http.Get, "/todos"))

  assert response.status == 404
}

pub fn unrecognized_route_includes_path_test() {
  let response =
    server.handler(simulate.request(http.Get, "/_matrix/client/unbekannt"))

  assert response.status == 404
  assert simulate.read_body(response)
    == "{\"errcode\":\"M_UNRECOGNIZED\",\"error\":\"Unrecognized request: /_matrix/client/unbekannt\"}"
}

pub fn method_not_allowed_includes_method_test() {
  let response = error.method_not_allowed("DELETE")

  assert response.status == 405
  assert simulate.read_body(response)
    == "{\"errcode\":\"M_UNRECOGNIZED\",\"error\":\"Method not allowed: DELETE\"}"
}

pub fn health_returns_200_test() {
  let response =
    server.handler(simulate.request(http.Get, "/_matrix/client/v1/health"))

  assert response.status == 200
  assert simulate.read_body(response) == "{}"
}

pub fn health_rejects_post_test() {
  let response =
    server.handler(simulate.request(http.Post, "/_matrix/client/v1/health"))

  assert response.status == 405
}

pub fn matrix_error_serializes_error_code_test() {
  let response = error.matrix_error(403, error.MForbidden, "Zugriff verweigert")

  assert response.status == 403
  assert simulate.read_body(response)
    == "{\"errcode\":\"M_FORBIDDEN\",\"error\":\"Zugriff verweigert\"}"
}

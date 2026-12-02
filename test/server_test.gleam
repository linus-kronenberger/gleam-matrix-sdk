import gleam/http
import gleeunit
import server
import wisp/simulate

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn todo_prototype_removed_test() {
  let response = server.handler(simulate.request(http.Get, "/todos"))

  assert response.status == 404
}

pub fn unrecognized_route_uses_matrix_error_format_test() {
  let response =
    server.handler(simulate.request(http.Get, "/_matrix/client/unbekannt"))

  assert response.status == 404
  assert simulate.read_body(response)
    == "{\"errcode\":\"M_UNRECOGNIZED\",\"error\":\"Unrecognized request\"}"
}

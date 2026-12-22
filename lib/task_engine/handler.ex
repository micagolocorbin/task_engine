defmodule TaskEngine.Handler do
  def handle(request) do
    request
    |> parse()
    |> route()
    |> format_response()
  end

  defp parse(request) do
    [request_line | _] = String.split(request, "\n")
    [method, path, _] = String.split(request_line, " ")
    %{method: method, path: path, status: nil, resp_body: ""}
  end

  defp route(%{method: "GET", path: "/"} = conv) do
    %{conv | status: 200, resp_body: "Welcome to Task Engine"}
  end

  defp route(%{method: "GET", path: "/about"} = conv) do
    %{conv | status: 200, resp_body: "A task management server built with Elixir"}
  end

  defp route(%{method: "GET", path: "/tasks"} = conv) do
    %{conv | status: 200, resp_body: "Learn Elixir, Study OTP, Build Sentinel"}
  end

  defp route(%{method: "GET", path: "/tasks/" <> id} = conv) do
    case Integer.parse(id) do
      {parsed_id, ""} when parsed_id > 0 ->
        %{conv | status: 200, resp_body: "Task with the id: #{parsed_id}"}

      _ ->
        %{conv | status: 400, resp_body: "Invalid task ID"}
    end
  end

  defp route(conv) do
    %{conv | status: 404, resp_body: "Not Found"}
  end

  defp format_response(%{resp_body: resp_body, status: status}) do
    """
    HTTP/1.1 #{status} #{status_reason(status)}
    Content-Type: text/html
    Content-Length: #{byte_size(resp_body)}

    #{resp_body}\
    """
  end

  defp status_reason(code) do
    %{
      200 => "OK",
      201 => "Created",
      400 => "Bad Request",
      401 => "Unauthorized",
      403 => "Forbidden",
      404 => "Not Found",
      500 => "Internal Server Error"
    }[code]
  end
end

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
    %{method: method, path: path, resp_body: ""}
  end

  defp route(_conv) do
    %{method: "GET", path: "/tasks", resp_body: "Learn Elixir, Study OTP, Build Sentinel"}
  end

  defp format_response(_conv) do
    """
    HTTP/1.1 200 OK
    Content-Type: text/html
    Content-Length: 39

    Learn Elixir, Study OTP, Build Sentinel
    """
  end
end

# request = """
# GET /tasks HTTP/1.1
# Host: example.com
# User-Agent: ExampleBrowser/1.0
# Accept: */*
# """

# mix format
# mix compile --warnings-as-errors

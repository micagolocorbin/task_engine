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

  defp route(%{method: "GET", path: "/tasks"} = conv) do
    %{conv | resp_body: "Learn Elixir, Study OTP, Build Sentinel"}
  end

  defp format_response(%{resp_body: resp_body}) do
    """
    HTTP/1.1 200 OK
    Content-Type: text/html
    Content-Length: #{byte_size(resp_body)}

    #{resp_body}\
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

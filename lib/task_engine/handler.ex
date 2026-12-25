defmodule TaskEngine.Handler do
  @pages_dir Path.expand("../../pages", __DIR__)

  def handle(request) do
    request
    |> parse()
    |> rewrite_path()
    |> route()
    |> track()
    |> format_response()
  end

  defp parse(request) do
    [request_line | _] = String.split(request, "\n")
    [method, path, _] = String.split(request_line, " ")
    %{method: method, path: path, status: nil, resp_body: ""}
  end

  defp rewrite_path(%{path: "/todos"} = conv) do
    %{conv | path: "/tasks"}
  end

  defp rewrite_path(%{path: "/todos/" <> rest} = conv) do
    %{conv | path: "/tasks/" <> rest}
  end

  defp rewrite_path(conv), do: conv

  defp route(%{method: "GET", path: "/"} = conv) do
    %{conv | status: 200, resp_body: "Welcome to Task Engine"}
  end

  defp route(%{method: "GET", path: "/about"} = conv) do
    @pages_dir
    |> Path.join("about.html")
    |> File.read()
    |> handle_file(conv)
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

  defp handle_file({:ok, content}, conv) do
    %{conv | status: 200, resp_body: content}
  end

  defp handle_file({:error, :enoent}, conv) do
    %{conv | status: 404, resp_body: "File does not exist"}
  end

  defp handle_file({:error, _reason}, conv) do
    %{conv | status: 500, resp_body: "Internal Server Error"}
  end

  defp track(%{status: 404, path: path} = conv) do
    IO.puts("Warning: #{path}")
    conv
  end

  defp track(%{status: 500, path: path} = conv) do
    IO.puts("Error: #{path}")
    conv
  end

  defp track(conv), do: conv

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

defmodule TaskEngineTest do
  use ExUnit.Case
  doctest TaskEngine

  test "greets the world" do
    assert TaskEngine.hello() == :world
  end
end

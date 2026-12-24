defmodule FunRegistryTest do
  use ExUnit.Case

  setup do
    FunRegistry.start()
    FunRegistry.clear!()
  end

  test "runs the registered function with the given arguments" do
    FunRegistry.set!(Calculator, :add, fn a, b -> a + b end)

    assert FunRegistry.run!(Calculator, :add, [1, 2]) == 3
  end

  test "returns a registered value for any two arguments" do
    FunRegistry.set!(Calculator, :add, 10)

    assert FunRegistry.run!(Calculator, :add, [1, 2]) == 10
  end

  test "replaces an earlier registration" do
    FunRegistry.set!(Calculator, :add, 10)
    FunRegistry.set!(Calculator, :add, 20)

    assert FunRegistry.run!(Calculator, :add, [1, 2]) == 20
  end

  test "keeps functions of different modules and names apart" do
    FunRegistry.set!(Calculator, :add, 1)
    FunRegistry.set!(Calculator, :sub, 2)
    FunRegistry.set!(Other, :add, 3)

    assert FunRegistry.run!(Calculator, :add, [0, 0]) == 1
    assert FunRegistry.run!(Calculator, :sub, [0, 0]) == 2
    assert FunRegistry.run!(Other, :add, [0, 0]) == 3
  end

  test "raises in the caller, and keeps working after a function raises" do
    FunRegistry.set!(Calculator, :add, fn _, _ -> raise ArgumentError, "oops" end)

    assert_raise ArgumentError, "oops", fn -> FunRegistry.run!(Calculator, :add, [1, 2]) end
    assert_raise ArgumentError, "oops", fn -> FunRegistry.run!(Calculator, :add, [1, 2]) end
  end

  test "raises when the function is not registered" do
    assert_raise RuntimeError, "Function 'Elixir.Calculator.add' not registered", fn ->
      FunRegistry.run!(Calculator, :add, [1, 2])
    end
  end

  test "clear! removes every function" do
    FunRegistry.set!(Calculator, :add, 10)
    FunRegistry.clear!()

    assert FunRegistry.list() == %{}
  end
end

defmodule Element.FileTest do
  use ExUnit.Case, async: true

  test "writes to a file", %{tmp_dir: tmp_dir} do
    file_path = Path.join(tmp_dir, "test.txt")
    test_name = {:via, Registry, {Element.File, file_path}}

    assert {:ok, _pid} = Element.File.start_link(name: test_name)
    assert Element.File.get(test_name) == nil

    Element.File.put(test_name, "foo")
    assert Element.File.get(test_name) == "foo"
    assert File.read!(file_path) == "foo"
  end

  test "deletes a file and returns its contents", %{tmp_dir: tmp_dir} do
    file_path = Path.join(tmp_dir, "test_delete.txt")
    test_name = {:via, Registry, {Element.File, file_path}}

    assert {:ok, _pid} = Element.File.start_link(name: test_name)
    Element.File.put(test_name, "foo")
    
    assert Element.File.delete(test_name) == "foo"
    refute File.exists?(file_path)
    assert Element.File.get(test_name) == nil
  end

  test "reconciles state when file is modified out-of-band", %{tmp_dir: tmp_dir} do
    file_path = Path.join(tmp_dir, "reconcile.txt")
    test_name = {:via, Registry, {Element.File, file_path}}

    assert {:ok, _pid} = Element.File.start_link(name: test_name)
    Element.File.put(test_name, "original")
    
    # Modify file out-of-band
    File.write!(file_path, "changed")
    
    # Agent still thinks it's "original"
    assert Element.File.get(test_name) == "original"
    
    # Reconcile
    Element.File.reconcile(test_name)
    
    # Agent should now have "changed"
    assert Element.File.get(test_name) == "changed"
  end
end

require "minitest/autorun"
require "rbdafny"

class RbDafnyTest < Minitest::Test
  MODEL = File.expand_path("../examples/booking.dfy", __dir__)

  def test_dafny_contracts
    good = RbDafny.verify_file(MODEL)
    assert_equal :verified, good.status, good.output
    assert good.success?
    bad = RbDafny.verify("method Bad() { assert false; }")
    assert_equal :unverified, bad.status, bad.output
    refute bad.success?
    assert_match(/assertion might not hold/, bad.output)
  end

  def test_no_proof
    result = RbDafny.verify("datatype Color = Red | Blue")
    assert_equal :inconclusive, result.status, result.output
    refute result.success?
  end

  def test_invalid_input
    assert_equal :error, RbDafny.verify("method (").status
    assert_raises(ArgumentError) { RbDafny.verify_file("x.txt") }
    assert_raises(ArgumentError) { RbDafny.verify_file(MODEL, timeout: 0) }
  end

  def test_timeout
    assert_equal :timeout, RbDafny.verify("method A() {}", timeout: 0.01).status
  end
end

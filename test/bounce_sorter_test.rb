# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/bounce_sorter"

class BounceSorterTest < Minitest::Test
  E = BounceSorter::Event

  def test_classify_by_code_class
    assert_equal :hard, BounceSorter.classify("550 5.1.1")
    assert_equal :hard, BounceSorter.classify("5.7.1")
    assert_equal :soft, BounceSorter.classify("452 4.2.2")
    assert_equal :soft, BounceSorter.classify("421")
    assert_equal :unclassified, BounceSorter.classify("")
    assert_equal :unclassified, BounceSorter.classify(nil)
    assert_equal :unclassified, BounceSorter.classify("2.0.0")
  end

  def test_hard_bounce_is_removed
    r = BounceSorter.sort([E.new(email: "a@example.com", code: "550")])
    assert_equal ["a@example.com"], r.remove
    assert_empty r.retry
  end

  def test_soft_bounce_waits_for_a_retry
    r = BounceSorter.sort([E.new(email: "b@example.com", code: "452")])
    assert_equal ["b@example.com"], r.retry
    assert_empty r.remove
  end

  def test_hard_wins_over_soft_for_the_same_address
    r = BounceSorter.sort([E.new(email: "c@example.com", code: "452"), E.new(email: "C@example.com", code: "550")])
    assert_equal ["c@example.com"], r.remove
    assert_empty r.retry
  end

  def test_soft_limit_is_only_applied_when_you_set_one
    rows = [E.new(email: "d@example.com", code: "421"), E.new(email: "d@example.com", code: "421")]
    assert_equal ["d@example.com"], BounceSorter.sort(rows).retry
    assert_equal ["d@example.com"], BounceSorter.sort(rows, soft_limit: 2).remove
    assert_equal ["d@example.com"], BounceSorter.sort(rows, soft_limit: 3).retry
  end

  def test_rows_without_a_code_go_to_review
    r = BounceSorter.sort([E.new(email: "e@example.com", code: nil)])
    assert_equal ["e@example.com"], r.review
    assert_equal 1, r.unclassified
  end

  def test_counts
    rows = [E.new(email: "a@x.test", code: "550"), E.new(email: "b@x.test", code: "421"), E.new(email: "c@x.test", code: "")]
    r = BounceSorter.sort(rows)
    assert_equal [1, 1, 1], [r.hard, r.soft, r.unclassified]
  end

  def test_bounce_rate_matches_the_glossary_example
    # 500 sent and 40 hard bounces is 8.0%
    assert_in_delta 8.0, BounceSorter.rate(40, 500), 0.0001
    assert_in_delta 0.2, BounceSorter.rate(1, 500), 0.0001
  end

  def test_rate_rejects_bad_input
    assert_raises(ArgumentError) { BounceSorter.rate(1, 0) }
    assert_raises(ArgumentError) { BounceSorter.rate(-1, 10) }
    assert_raises(ArgumentError) { BounceSorter.sort([], soft_limit: 0) }
  end

  def test_parse_skips_header_and_blank_lines
    events = BounceSorter.parse("email,code\nA@x.test,550 5.1.1\n\nb@x.test,\n")
    assert_equal 2, events.size
    assert_equal "550 5.1.1", events.first.code
    assert_equal "", events.last.code
  end
end

# frozen_string_literal: true

# Sorts bounce events into hard and soft bounces, the way the GTM glossary entry "Email Bounce" defines them:
#   hard bounce = permanent failure (an address or domain that does not exist): remove the address.
#   soft bounce = temporary failure (a full mailbox, a server briefly unavailable): the message may succeed later.
# Source page: https://www.onegtmlab.dev/glossary/email-bounce
#
# The page says a bounce is returned "usually with a code explaining why". This tool reads that code by its class:
# a status starting 5 (5xx or 5.x.x) is permanent, one starting 4 (4xx or 4.x.x) is temporary. That is the
# standard reply-code split; the glossary page itself only gives the permanent versus temporary definition.
# A row with no usable code is left "unclassified" for a person to look at, never guessed.
module BounceSorter
  Event = Struct.new(:email, :code, keyword_init: true)

  module_function

  # Returns :hard, :soft or :unclassified.
  def classify(code)
    first = code.to_s.strip[0]
    case first
    when "5" then :hard
    when "4" then :soft
    else :unclassified
    end
  end

  # Result of sorting a list of events.
  #   remove: addresses to remove (any hard bounce, plus soft ones that reached soft_limit, if you set one)
  #   retry:  addresses with only soft bounces below the limit
  #   review: addresses whose only rows have no usable code
  Result = Struct.new(:remove, :retry, :review, :hard, :soft, :unclassified, keyword_init: true)

  def sort(events, soft_limit: nil)
    raise ArgumentError, "soft_limit must be 1 or more" if soft_limit && soft_limit < 1

    by_email = events.group_by { |e| e.email.to_s.strip.downcase }
    by_email.delete("")
    remove = []
    retry_list = []
    review = []
    hard = soft = unclassified = 0
    by_email.each do |email, rows|
      kinds = rows.map { |r| classify(r.code) }
      hard += kinds.count(:hard)
      soft += kinds.count(:soft)
      unclassified += kinds.count(:unclassified)
      if kinds.include?(:hard)
        remove << email
      elsif kinds.include?(:soft)
        soft_count = kinds.count(:soft)
        (soft_limit && soft_count >= soft_limit ? remove : retry_list) << email
      else
        review << email
      end
    end
    Result.new(remove: remove.sort, retry: retry_list.sort, review: review.sort,
               hard: hard, soft: soft, unclassified: unclassified)
  end

  # Bounce rate = bounces / emails sent, as a percentage rounded to one decimal.
  def rate(bounces, sent)
    raise ArgumentError, "sent must be 1 or more" unless sent.is_a?(Integer) && sent >= 1
    raise ArgumentError, "bounces cannot be negative" if bounces.negative?

    (bounces * 100.0 / sent).round(1)
  end

  # Reads "email,code" lines. A header line starting with "email" is skipped. No quoted commas.
  def parse(text)
    text.each_line.filter_map do |line|
      email, code = line.chomp.split(",", 2).map { |s| s&.strip }
      next if email.nil? || email.empty? || email.downcase == "email"

      Event.new(email: email, code: code)
    end
  end
end

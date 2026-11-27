# email-bounce-sorter

A small Ruby command-line tool for the idea behind the GTM glossary entry
[Email Bounce](https://www.onegtmlab.dev/glossary/email-bounce): sort a list of bounces into the ones to remove and the ones that may succeed later,
and work out the bounce rate.

What the glossary entry teaches, and what this tool does with it:

- A **hard bounce** is a permanent failure, such as an address or domain that does not exist; the address should be removed. The tool lists it under `remove`.
- A **soft bounce** is temporary, such as a full mailbox or a server that is briefly unavailable; the message may succeed later. The tool lists it under `retry`.
- Bounces affect more than the one message, and keeping them low is one of the basic conditions of good deliverability, so the tool also prints the bounce rate
  (bounces divided by emails sent). The entry's own example, 500 emails sent and 40 hard bounces, comes out at 8.0% in the tests.
- Teams reduce bounces by verifying addresses before sending and removing hard bounces at once.

The entry says a bounce comes back "usually with a code explaining why". The tool reads that code by its first digit, the standard reply-code split:
5 (5xx or 5.x.x) is permanent, 4 is temporary. A row with no usable code goes to `review` for a person to look at; it is never guessed.
The glossary page gives no number for how many soft bounces are too many, so there is no default: pass `--soft-limit N` if you want an address with N or more
soft bounces moved to `remove`. Ruby 3 or later, standard library only.

```bash
ruby bin/email-bounce-sorter examples/bounces.csv --sent 500
ruby bin/email-bounce-sorter examples/bounces.csv --sent 500 --soft-limit 2 --out out
```

Input is lines of `email,code` (no quoted commas). The rate counts bounce rows, not unique addresses.

## Test

```bash
ruby test/bounce_sorter_test.rb
```

The addresses in `examples/` are made up, on reserved example domains. MIT licensed.

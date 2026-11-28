Gem::Specification.new do |s|
  s.name = "email-bounce-sorter"
  s.version = "1.0.0"
  s.summary = "Ruby CLI that sorts email bounces into hard (remove), soft (retry later) and unclassified by reply-code class, and works out the bounce rate"
  s.description = "Ruby CLI that sorts email bounces into hard (remove), soft (retry later) and unclassified by reply-code class, and works out the bounce rate."
  s.authors = ["Jainendra Ojha"]
  s.email = ["account@onegtmlab.dev"]
  s.license = "MIT"
  s.homepage = "https://www.onegtmlab.dev/glossary/email-bounce"
  s.metadata = { "source_code_uri" => "https://github.com/jaizendra-netizen/email-bounce-sorter" }
  s.required_ruby_version = ">= 2.7"
  s.files = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md"]
  s.bindir = "bin"
  s.executables = ["email-bounce-sorter"]
end

Gem::Specification.new do |s|
  s.metadata["allowed_push_host"] = "https://example.invalid"
  s.name = "rbdafny"
  s.version = "0.1.0.pre"
  s.authors = ["RbDafny contributors"]
  s.summary = "Verify contracts with Dafny from Ruby"
  s.required_ruby_version = ">= 3.1"
  s.files = Dir["lib/**/*.rb", "examples/*", "exe/*", "README.md"]
  s.bindir = "exe"
  s.executables = ["rbdafny"]
end

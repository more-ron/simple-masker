# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "simple-masker"
  spec.version = File.read(File.expand_path("VERSION", __dir__)).strip
  spec.authors = ["MoreRon"]
  spec.email = ["more.ron.too@gmail.com"]

  spec.summary = "A simple implementation of a presenter pattern"
  spec.description = "Acts like a SimpleDelegator implementing a decorator pattern except that it hides the object's methods instead of delegating them by default. Useful for hiding the ugly beast behind the mask."
  spec.homepage = "https://github.com/more-ron/simple-masker"
  spec.license = "MIT"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = [
    "LICENSE.txt",
    "README.md",
    "lib/simple-masker.rb"
  ]
  spec.extra_rdoc_files = [
    "LICENSE.txt",
    "README.md"
  ]
  spec.require_paths = ["lib"]
end


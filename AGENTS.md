# AGENTS.md

Guidance for AI coding agents working in `simple-masker`.

## Project Overview

`simple-masker` is a lightweight Ruby gem implementing the presenter/masker pattern. Unlike Ruby's `SimpleDelegator`, `SimpleMasker` hides all methods of the wrapped object by default and exposes only explicitly revealed methods via `Forwardable`.

- **Zero runtime dependencies**: uses only Ruby's standard library (`forwardable`). Do not add runtime gem dependencies (e.g., Rails/ActiveSupport).
- **Single-file library**: all implementation lives in `lib/simple-masker.rb`.

## Repository Layout

- `lib/simple-masker.rb` — `SimpleMasker` class (`initialize`, `.masks`, `.reveal_method`, private `_get_masked_object` and `_set_masked_object`).
- `spec/spec_helper.rb` — RSpec configuration (`require "simple-masker"`, random order, `:focus` filter).
- `spec/lib/simple-masker_spec.rb` — RSpec test suite.
- `Rakefile` — Bundler setup, `Jeweler::Tasks` gem definition, RSpec task (`:spec`, default), and RDoc task (`:rdoc`).
- `simple-masker.gemspec` — Hand-maintained gemspec reading `VERSION`.
- `VERSION` — Current gem version (`1.0.0`).
- `Gemfile` — Development dependencies (`rdoc`, `bundler`, `jeweler`, `rspec`, `shoulda`).
- `.travis.yml` — Historical CI config (`bundle exec rake spec`, Ruby 1.8.7–2.0.0).

## Commands

- **Run tests**: `bundle exec rake spec` (or `bundle exec rake`, or `bundle exec rspec`)
- **Generate docs**: `bundle exec rake rdoc` (outputs to `rdoc/`)
- **Build gem**: `gem build simple-masker.gemspec`

### Environment & Legacy Toolchain Caveats

- This project was written in 2013 for Ruby 1.8.7–2.0.0 with RSpec 2.13, Jeweler 1.8.4, and Bundler 1.x.
- `Gemfile.lock` is gitignored, though a local lockfile may exist pinning those older gem versions; `Gemfile` also uses `http://rubygems.org`.
- On modern Ruby/Bundler setups, `bundle exec rake spec` may fail due to missing/incompatible legacy gems. Do **not** upgrade or rewrite `Gemfile`, `Gemfile.lock`, `Rakefile`, or `spec_helper.rb` to modern versions unless explicitly requested.

## Architecture & Conventions

- **Method collision avoidance**: internal helper methods and ivars in `SimpleMasker` are underscore-prefixed (`_get_masked_object`, `_set_masked_object`, `@_masked_object`) and kept `private` so they do not collide with subclass methods or revealed methods. Maintain this convention for any new internals.
- **Self-masking guard**: `_set_masked_object` raises `ArgumentError` (`"cannot mask self"`) when `self.equal?(masked_object)`. Preserve this invariant.
- **Code style**:
  - 2-space indentation, standard Ruby formatting.
  - Keep RDoc comments on `SimpleMasker` and its public class methods accurate and up to date with any API changes.
- **Testing conventions**:
  - Mirror `lib/` paths under `spec/lib/` (e.g., `spec/lib/simple-masker_spec.rb`).
  - Define fixture/helper classes inside `module SimpleMasker::Tests` so specs do not pollute the top-level namespace.
  - Existing specs use RSpec 2 `should` / `should_not` syntax and `spec_helper.rb` sets `treat_symbols_as_metadata_keys_with_true_values = true`. Match the existing RSpec version unless migrating RSpec is part of the task.
  - Note: in `spec/lib/simple-masker_spec.rb`, the existing `describe ".hides"` example lacks an explicit matcher (`masked_man.ugly_beast == ugly_beast`); keep this in mind if touching specs.

## Change & Release Boundaries

- **Do not modify `Rakefile`, `VERSION`, `simple-masker.gemspec`, or release/packaging metadata** unless explicitly requested (per `README.md`).
- If adding nested files under `lib/` when packaging changes are in scope, update `spec.files` in `simple-masker.gemspec` accordingly.
- Add or update tests in `spec/` for any behavior changes.

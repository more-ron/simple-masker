# simple-masker

[![Build Status][travis-badge]][travis]

A lightweight Ruby implementation of the presenter/masker pattern.

Unlike Ruby's `SimpleDelegator`, which delegates all methods of the wrapped
object by default, `SimpleMasker` hides all methods by default and exposes only
the ones you explicitly reveal. This allowlist approach makes it especially
useful for adding a layer of security around sensitive information that should
never be revealed in certain parts of an application (such as views, templates,
public APIs, or serializers). It has zero runtime dependencies (using only
`Forwardable` from Ruby's standard library).

## Installation

Add this line to your application's `Gemfile`:

```ruby
gem "simple-masker"
```

And then execute:

```sh
bundle install
```

Or install it yourself as:

```sh
gem install simple-masker
```

## Usage

Subclass `SimpleMasker`, declare what it wraps with `masks`, reveal any methods
you want to delegate with `reveal_method`, and add your own presenter methods:

```ruby
require "simple-masker"

class User
  attr_reader :first_name, :last_name, :password_hash

  def initialize(first_name, last_name, password_hash)
    @first_name = first_name
    @last_name = last_name
    @password_hash = password_hash
  end
end

class UserPresenter < SimpleMasker
  masks :user
  reveal_method :first_name, :last_name

  def full_name
    "#{user.first_name} #{user.last_name}"
  end
end

user = User.new("Ada", "Lovelace", "secret-hash")
presenter = UserPresenter.new(user)

# Revealed methods are delegated to the wrapped object
presenter.first_name                # => "Ada"
presenter.last_name                 # => "Lovelace"

# Custom presenter methods can access the wrapped object via `masks`
presenter.full_name                 # => "Ada Lovelace"
presenter.user                      # => #<User ...>

# Unrevealed methods remain hidden
presenter.respond_to?(:first_name)    # => true
presenter.respond_to?(:password_hash) # => false
presenter.password_hash               # => raises NoMethodError
```

### Protecting Sensitive Information

Because `SimpleMasker` hides everything by default, you can wrap domain objects
before passing them into views, templates, public API serializers, or
third-party integrations so sensitive fields can never be accidentally exposed.
Omit `masks` (or mark the reader `private`) to prevent callers from reaching
the underlying object:

```ruby
class Customer
  attr_reader :id, :name, :ssn, :api_token, :card_number

  def initialize(id, name, ssn, api_token, card_number)
    @id = id
    @name = name
    @ssn = ssn
    @api_token = api_token
    @card_number = card_number
  end
end

class PublicCustomerProfile < SimpleMasker
  masks :customer
  private :customer

  reveal_method :id, :name

  def masked_card
    "****-****-****-#{customer.card_number[-4, 4]}"
  end
end

customer = Customer.new(42, "Ada Lovelace", "123-45-6789", "tok_live_secret", "4111-1111-1111-4242")
profile = PublicCustomerProfile.new(customer)

# Safe fields and redacted values are accessible
profile.name         # => "Ada Lovelace"
profile.masked_card  # => "****-****-****-4242"

# Sensitive fields and the raw object cannot be accessed
profile.ssn          # => raises NoMethodError
profile.api_token    # => raises NoMethodError
profile.customer     # => raises NoMethodError
```

### API Overview

* `masks :name` — Defines a method with the given name that returns the wrapped
  object, making it easy to reference inside presenter methods.
* `reveal_method :method_one, :method_two` — Explicitly delegates one or more
  methods to the wrapped object via `Forwardable`. It can be called with one or
  more method names, and can be called multiple times in a class definition.

## [Documentation](http://more-ron.github.io/simple-masker/)

## Contributing to simple-masker

* Check out the latest `master` branch to make sure the feature hasn't been
  implemented or the bug hasn't been fixed yet.
* Check out the issue tracker to make sure someone hasn't already requested or
  contributed it.
* Fork the project.
* Start a feature/bugfix branch.
* Commit and push until you are happy with your contribution.
* Make sure to add tests for it. This is important so I don't unintentionally
  break it in a future version.
* Please try not to mess with the `Rakefile`, version, or history. If you want
  to have your own version, or it is otherwise necessary, that is fine, but
  please isolate it to its own commit so I can cherry-pick around it.

## Copyright

Copyright (c) 2013 MoreRon. See `LICENSE.txt` for further details.

[travis]: https://travis-ci.org/more-ron/simple-masker
[travis-badge]: https://travis-ci.org/more-ron/simple-masker.png

.PHONY: test

ELIXIR_IMAGE?=elixir:1.20.5-otp-28

test:
	docker run --rm -v $(PWD):/app -w /app -e MIX_ENV=test $(ELIXIR_IMAGE) mix test

PREFIX ?= /usr/local
DESTDIR ?=
SHELL ?= /bin/sh

.PHONY: test test-install-ownership install

test: test-install-ownership
	bash test/az-test.sh
	bash test/abe-test.sh

# Exercise the public target in isolation, including an occupied prefix. A
# missing target or an unrelated build error must not count as a refusal.
test-install-ownership:
	@set -eu; stage=$$(mktemp -d); trap 'rm -rf -- "$$stage"' EXIT; \
	  bin="$$stage/usr/bin"; \
	  $(MAKE) -s install DESTDIR="$$stage" PREFIX=/usr >"$$stage/log" 2>&1 && exit 1; \
	  grep -Fq 'Ashtray-Archer/az' "$$stage/log"; test ! -e "$$stage/usr"; \
	  mkdir -p "$$bin"; printf '%s\n' maintained >"$$stage/expected"; \
	  cp "$$stage/expected" "$$bin/az"; ln -s ../../expected "$$bin/abe"; \
	  $(MAKE) -s install DESTDIR="$$stage" PREFIX=/usr >"$$stage/log" 2>&1 && exit 1; \
	  grep -Fq 'install-indeed' "$$stage/log"; test -L "$$bin/abe"; \
	  test "$$(cat "$$bin/abe")" = maintained; cmp "$$stage/expected" "$$bin/az"; \
	  echo 'PASS install leaves shopping commands alone'

# The two September 1 migration copies are test inputs, never install sources.
install:
	$(error Choose install-indeed, install-jobicy or install-nhtsa-vin after building. Install az and abe from Ashtray-Archer/az)

# Kitchen owns the product build, installation and installed-command tests.
GREASE ?= grease
KITCHEN_ROOT ?=
# Validate the whole destination, including shared library names, before
# dispatching to the producer. Each recipe installs one client per invocation.
guard_client = "$(GREASE)" checkpoints/guard-client.grease "$(patsubst install-%,%,$@)" "$(DESTDIR)$(PREFIX)"

.PHONY: test-coinstall
test-coinstall:
	"$(GREASE)" test/coinstall.grease "$(AZ_ROOT)" "$(CURDIR)" "$(KITCHEN_ROOT)" "$(GREASE)"

.PHONY: jobicy install-jobicy jobicy-test
jobicy:
	test -n "$(KITCHEN_ROOT)"
	"$(GREASE)" "$(KITCHEN_ROOT)/tasks/jobicy-cli/1.grease" build "$(CURDIR)"

install-jobicy:
	test -n "$(KITCHEN_ROOT)"
	$(guard_client)
	"$(GREASE)" "$(KITCHEN_ROOT)/tasks/jobicy-cli/1.grease" install "$(CURDIR)" "$(DESTDIR)$(PREFIX)"

jobicy-test:
	test -n "$(KITCHEN_ROOT)"
	"$(GREASE)" "$(KITCHEN_ROOT)/tasks/jobicy-cli/1.grease" test "$(CURDIR)"

# Separate Indeed client; the existing Jobicy targets remain available.
IDRIC ?= idris2
ICK ?= ick
ICK_FLAGS ?=
ICU_ROOT ?=
.PHONY: indeed indeed-test install-indeed
indeed:
	"$(GREASE)" checkpoints/indeed/build.grease

indeed-test:
	"$(GREASE)" checkpoints/indeed/check.grease

install-indeed:
	$(guard_client)
	"$(GREASE)" checkpoints/indeed/install.grease "$(DESTDIR)$(PREFIX)"

# NHTSA vPIC typed Idriç client; prerequisites are installed by a separately
# source-pinned Kitchen stage, never silently fetched by make.
NHTSA_PROGRAM ?= $(CURDIR)/build/exec/nhtsa-vin
.PHONY: nhtsa-vin install-nhtsa-vin nhtsa-vin-test
nhtsa-vin:
	test -n "$(ICU_ROOT)" && test -f "$(ICU_ROOT)/native/transport.c"
	"$(IDRIC)" --build nhtsa-vin.ipkg
	test -d build/exec/nhtsa-vin_app
	"$(ICK)" -fno-link-libatomic $(ICK_FLAGS) -std=c11 -O2 -Wall -Wextra -Werror -fPIC -shared \
		"$(ICU_ROOT)/native/transport.c" \
		-o build/exec/nhtsa-vin_app/libicu_transport.so -lssl -lcrypto
	test -x build/exec/nhtsa-vin
	build/exec/nhtsa-vin --version

install-nhtsa-vin:
	$(guard_client)
	test -x build/exec/nhtsa-vin
	test -s build/exec/nhtsa-vin_app/libicu_transport.so
	install -d "$(DESTDIR)$(PREFIX)/bin/nhtsa-vin_app"
	cp -R build/exec/nhtsa-vin_app/. "$(DESTDIR)$(PREFIX)/bin/nhtsa-vin_app/"
	install -m 0755 build/exec/nhtsa-vin "$(DESTDIR)$(PREFIX)/bin/nhtsa-vin"
	"$(DESTDIR)$(PREFIX)/bin/nhtsa-vin" --version

nhtsa-vin-test:
	NHTSA_PROGRAM="$(NHTSA_PROGRAM)" bash test/nhtsa-vin-test.sh

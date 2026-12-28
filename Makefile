.PHONY: lint
lint:
	ruff check
	pyright

.PHONY: test
test:
	python3 -m unittest discover --verbose tests

.PHONY: benchmark
benchmark:
	PYTHONPATH=src python3 benchmarks/division.py

.PHONY: coverage
coverage:
	python3 -m coverage --version
	python3 -m coverage run --timid --branch -m unittest discover tests/
	python3 -m coverage report -m --fail-under=98 --show-missing --include="./src/*"

.PHONY: fmt
fmt:
	ruff check --fix --select I
	ruff format

.PHONY: fmt-travis
fmt-travis:
	ruff check --select I
	ruff format --check

PYREVERSE_OPTS = --output=pdf
.PHONY: view
view:
	-rm -Rf _pyreverse
	mkdir _pyreverse
	PYTHONPATH=src pyreverse ${PYREVERSE_OPTS} --project="justbases" src/justbases
	mv classes_justbases.pdf _pyreverse
	mv packages_justbases.pdf _pyreverse

.PHONY: docs
docs:
	cd doc/_build/html; zip -r ../../../docs *

.PHONY: yamllint
yamllint:
	yamllint --strict .github/workflows/*.yml
	yamllint --strict .yamllint.yaml

.PHONY: package
package:
	(umask 0022; python -m build; python -m twine check --strict ./dist/*)

.PHONY: check-typos
check-typos:
	typos

.PHONY: fix-typos
fix-typos:
	typos -w

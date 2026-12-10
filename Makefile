# Makefile : automatisation du projet Gestion de bibliotheque
# Utilisation : make <cible>   (make seul affiche l'aide)

# Dossier des executables de l'environnement virtuel
# (Windows : Scripts, Linux et macOS : bin)
ifeq ($(OS),Windows_NT)
    BIN := .venv/Scripts
else
    BIN := .venv/bin
endif

PYTHON ?= python
SEUIL  ?= 80

.DEFAULT_GOAL := help
.PHONY: help venv install test cov check run clean all

help:
	@echo "Cibles disponibles :"
	@echo "  make venv     cree l'environnement virtuel .venv"
	@echo "  make install  installe les dependances de developpement"
	@echo "  make test     lance les tests"
	@echo "  make cov      tests + couverture (rapport texte et HTML)"
	@echo "  make check    tests + seuil de couverture (SEUIL=$(SEUIL))"
	@echo "  make run      lance le programme"
	@echo "  make clean    supprime les fichiers generes"
	@echo "  make all      install + check"

# Cible fichier : recree seulement si .venv n'existe pas
.venv:
	$(PYTHON) -m venv .venv

venv: .venv

# Fichier temoin : reinstalle seulement si requirements-dev.txt a change
.venv/.installed: requirements-dev.txt | .venv
	$(BIN)/python -m pip install -r requirements-dev.txt
	touch .venv/.installed

install: .venv/.installed

test: install
	$(BIN)/python -m pytest

cov: install
	$(BIN)/python -m pytest --cov=bibliotheque --cov-branch --cov-report=term-missing --cov-report=html

check: install
	$(BIN)/python -m pytest --cov=bibliotheque --cov-branch --cov-fail-under=$(SEUIL)

run: install
	$(BIN)/python -m bibliotheque.main

all: install check

clean:
	rm -rf .pytest_cache htmlcov .coverage .tox .nox
	find . -type d -name __pycache__ -prune -exec rm -rf {} +

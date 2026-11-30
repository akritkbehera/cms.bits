#!/usr/bin/env python3
from os.path import exists, dirname, join


def _recipeLines(package, version, package_type, recipe_dir):
  yield "package: %s" % package
  yield "version: %s" % version
  yield 'architecture: "share"'
  yield 'force_revision: ""'
  yield 'hook: disable'

  override_file = join(recipe_dir, "%s.file" % package)
  recipe = ""
  add_source = True
  if exists(override_file):
    with open(override_file) as ref:
      header, recipe = ref.read().split("---", 1)
    if header.strip():
      from bits_helpers.utilities import yamlLoad, yamlDump
      spec = yamlLoad(header.strip())
      yield yamlDump(spec)
      add_source = "sources" not in spec

  if add_source:
    data_repo = package[5:]
    default_source = "https://github.com/cms-data/%s/archive/refs/tags/%s.tar.gz" % (data_repo, version)
    yield "sources:\n - %s" % default_source

  yield "---"
  if recipe.strip():
    yield recipe.strip()

  with open(join(recipe_dir, "%s.file" % package_type)) as ref:
    yield ref.read()


def generateRecipe(package, version, package_type, recipe_dir=dirname(__file__)):
  """Return generated recipe text, including the CLI trailing newline."""
  return "\n".join(_recipeLines(package, version, package_type, recipe_dir)) + "\n"


if __name__ == "__main__":
  import sys

  for line in _recipeLines(sys.argv[1], sys.argv[2], sys.argv[3], dirname(sys.argv[0])):
    print(line)

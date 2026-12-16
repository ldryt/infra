{ runCommand, python }:
runCommand "python-android.tar.gz" { } ''
  cd ${python}
  tar -czf "$out" lib/python3.* bin/python3.* bin/python3
''

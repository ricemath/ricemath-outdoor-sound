#!/usr/bin/env python3
"""Check shared user-page text with the Python standard library."""
import argparse
import re
from pathlib import Path


def self_test():
    """Given marked pages, when a required part changes, then name its fault."""
    reference = {'sound_level': 'Tells you how much sound reaches a listener.'}
    page = ('# Sample\n' + LANGUAGES + '\n## Release notes\n'
            '### SoundLevel\n**In plain words:** ' + reference['sound_level'] + '\n\n' + FOOTER)
    assert not check_page('sample.md', page, reference)
    cases = [
        (page.replace('### SoundLevel', '### Other'), 'missing function'),
        (page.replace('reaches a listener', 'reaches a house'), 'plain words'),
        (page.replace(FOOTER, '<!-- user-page -->'), 'footer'),
        (page.replace('# Sample', '# Sample fixture'), 'banned text'),
        (page.replace(LANGUAGES, ''), 'Languages'),
        (page.replace('## Release notes', '## Changes'), 'Release notes'),
    ]
    for changed, fault in cases:
        errors = check_page('sample.md', changed, reference)
        assert any('sample.md:' in error and fault in error for error in errors), errors
    print('page check: self-test passed')


if __name__ == '__main__':
    self_test()

<?php

declare(strict_types=1);

use RiceMath\OutdoorSound\Native;

require __DIR__ . '/support.php';

run(static function (): void {
    $page = (string) file_get_contents(ROOT . '/php/README.md');
    check(!str_contains($page, '<!-- package: in preparation -->'), 'the page still says in preparation');
    $found = preg_match('/## Example.*?```php\n(.*?)```.*?\nOutput:\n\n```text\n(.*?)```/s', $page, $parts);
    check($found === 1, 'the page has no example with its output');

    $folder = ROOT . '/target/php';
    if (!is_dir($folder . '/vendor')) {
        mkdir($folder . '/vendor', 0o777, true);
    }
    $autoload = realpath(__DIR__ . '/../src/autoload.php');
    file_put_contents($folder . '/vendor/autoload.php', "<?php\nrequire '" . $autoload . "';\n");
    file_put_contents($folder . '/example.php', $parts[1]);
    $command = escapeshellarg(PHP_BINARY) . ' -d ffi.enable=1 -d error_reporting=-1 '
        . escapeshellarg($folder . '/example.php') . ' 2>&1';
    $lines = [];
    exec($command, $lines, $status);
    check($status === 0, 'the example failed: ' . implode("\n", $lines));
    check(implode("\n", $lines) . "\n" === $parts[2], "the output differs from the page:\n" . implode("\n", $lines));

    $source = (string) file_get_contents(ROOT . '/php/src/OutdoorSound.php');
    preg_match_all('/public static function (\w+)\(/', $source, $methods);
    foreach ($methods[1] as $method) {
        check(str_contains($page, '`' . $method . '`'), "the page has no line for the call {$method}");
    }
    foreach (array_keys(exclusions(ROOT . '/php/not-in-this-package.tsv')) as $name) {
        check(str_contains($page, $name), "the page does not name the left-out function {$name}");
    }
    check(Native::libraryName() !== '', 'library name');
    echo "PAGE OK\n";
});

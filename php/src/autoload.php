<?php

declare(strict_types=1);

// Load the classes of this package without Composer.
spl_autoload_register(static function (string $class): void {
    $prefix = 'RiceMath\\OutdoorSound\\';
    if (strncmp($class, $prefix, strlen($prefix)) !== 0) {
        return;
    }
    $file = __DIR__ . '/' . str_replace('\\', '/', substr($class, strlen($prefix))) . '.php';
    if (is_file($file)) {
        require $file;
    }
});

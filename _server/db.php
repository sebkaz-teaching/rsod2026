<?php
declare(strict_types=1);

function rsod_config(): array
{
    $local = __DIR__ . '/config.local.php';
    $path = is_file($local) ? $local : __DIR__ . '/config.php';
    $config = require $path;

    // Register the consolidated PAS test even on deployments predating PAS.
    // Keep other keys/settings and any explicit combined key unchanged.
    if (!isset($config['answer_keys']['pas2026']['test-po-wykladach'])) {
        $combined = [];
        // Values are stable option IDs; the browser shuffles display letters.
        foreach ([1, 1, 2, 2, 3, 1, 1, 2, 2, 3] as $index => $points) {
            $combined['q' . ($index + 1)] = ['correct' => 'B', 'points' => $points];
        }
        $config['answer_keys']['pas2026']['test-po-wykladach'] = $combined;
    }

    // Stable option IDs for the recap of laboratory 1, shown at laboratory 2.
    if (!isset($config['answer_keys']['rsod2026']['lab02-start'])) {
        $key = [];
        foreach (['B', 'C', 'A', 'D', 'B', 'A', 'C', 'D'] as $index => $answer) {
            $key['q' . ($index + 1)] = ['correct' => $answer, 'points' => 1];
        }
        $config['answer_keys']['rsod2026']['lab02-start'] = $key;
    }

    // SQL recap before the first PL/pgSQL laboratory; preserve local overrides.
    if (!isset($config['answer_keys']['rsod2026']['lab05-start'])) {
        $key = [];
        foreach (['C', 'A', 'D', 'B', 'B', 'C', 'A', 'D'] as $index => $answer) {
            $key['q' . ($index + 1)] = ['correct' => $answer, 'points' => 1];
        }
        $config['answer_keys']['rsod2026']['lab05-start'] = $key;
    }

    // Final exam choices are scored separately from the manually reviewed code.
    if (!isset($config['answer_keys']['rsod2026']['final-lab10'])) {
        $key = [];
        foreach (['B', 'D', 'A', 'C', 'B', 'A', 'D', 'C'] as $index => $answer) {
            $key['q' . ($index + 1)] = ['correct' => $answer, 'points' => 1];
        }
        $config['answer_keys']['rsod2026']['final-lab10'] = $key;
    }

    return $config;
}

function rsod_db(): PDO
{
    static $pdo = null;
    if ($pdo !== null) {
        return $pdo;
    }

    $cfg = rsod_config();
    $dbPath = $cfg['db_path'];
    $dbDir = dirname($dbPath);
    if (!is_dir($dbDir)) {
        mkdir($dbDir, 0770, true);
    }

    $pdo = new PDO('sqlite:' . $dbPath);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->exec('PRAGMA journal_mode = WAL;');
    $pdo->exec(file_get_contents(__DIR__ . '/schema.sql'));

    return $pdo;
}

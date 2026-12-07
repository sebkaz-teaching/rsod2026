<?php
// Store final assessment snapshots. Student code is text and is never executed.
declare(strict_types=1);
require __DIR__ . '/db.php';
$cfg = rsod_config();
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: ' . $cfg['allowed_origin']);
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Vary: Origin');
header('Cache-Control: no-store');
function exam_error(int $status, string $message): void {
    http_response_code($status);
    echo json_encode(['error' => $message]);
    exit;
}
if (isset($_SERVER['HTTP_ORIGIN']) && $_SERVER['HTTP_ORIGIN'] !== $cfg['allowed_origin']) {
    exam_error(403, 'origin_not_allowed');
}
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }
if ($_SERVER['REQUEST_METHOD'] !== 'POST') { exam_error(405, 'method_not_allowed'); }
$raw = file_get_contents('php://input', false, null, 0, 196609);
if (strlen($raw) > 196608) { exam_error(413, 'payload_too_large'); }
$body = json_decode($raw, true);
if (!is_array($body)) { exam_error(400, 'invalid_json'); }
foreach (['request_id', 'email', 'group', 'sql_code', 'plpgsql_code', 'test_code'] as $field) {
    if (!isset($body[$field]) || !is_string($body[$field])) { exam_error(422, 'invalid_' . $field); }
    $body[$field] = trim($body[$field]);
}
if (!preg_match('/^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/D', $body['request_id'])) {
    exam_error(422, 'invalid_request_id');
}
$email = strtolower($body['email']);
if (strlen($email) > 254 || !filter_var($email, FILTER_VALIDATE_EMAIL)) { exam_error(422, 'invalid_email'); }
$domain = substr($email, strrpos($email, '@') + 1);
if (!preg_match('/(?:^|\.)wat\.edu\.pl$/D', $domain)) { exam_error(422, 'email_domain_not_allowed'); }
if (!in_array($body['group'], ['1', '2', '3'], true)) { exam_error(422, 'invalid_group'); }
foreach (['sql_code', 'plpgsql_code', 'test_code'] as $field) {
    if ($body[$field] === '' || strlen($body[$field]) > 48000 || str_contains($body[$field], "\0")) {
        exam_error(422, 'invalid_' . $field);
    }
}
$key = $cfg['answer_keys']['rsod2026']['final-lab10'] ?? null;
if (!is_array($key) || count($key) !== 8) { exam_error(503, 'exam_not_configured'); }
$input = $body['answers'] ?? null;
if (!is_array($input) || count($input) !== 8 || array_diff(array_keys($input), array_keys($key))) {
    exam_error(422, 'invalid_answers');
}
$answers = [];
$score = 0;
$maxScore = 0;
foreach ($key as $id => $spec) {
    if (!isset($input[$id]) || !is_string($input[$id]) || !in_array($input[$id], ['A', 'B', 'C', 'D'], true)) {
        exam_error(422, 'invalid_answers');
    }
    $answers[$id] = $input[$id];
    $maxScore += $spec['points'];
    if ($input[$id] === $spec['correct']) { $score += $spec['points']; }
}
// Keep the existing assignment table and never write an automatic final grade.
$encoded = json_encode([
    'group' => $body['group'], 'closed_score' => (string)$score, 'closed_max' => (string)$maxScore,
    'closed_answers' => json_encode($answers), 'sql_code' => $body['sql_code'],
    'plpgsql_code' => $body['plpgsql_code'], 'test_code' => $body['test_code'],
], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
try {
    $db = rsod_db();
    $db->exec('PRAGMA busy_timeout = 5000');
    $db->beginTransaction();
    $insert = $db->prepare('INSERT INTO assignment_submissions
        (request_id, course, lecture, email, partner_email, authors, answers, submitted_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?) ON CONFLICT(request_id) DO NOTHING');
    $insert->execute([$body['request_id'], 'rsod2026', 'final-lab10', $email, '',
        'Grupa ' . $body['group'], $encoded, gmdate('c')]);
    $select = $db->prepare('SELECT * FROM assignment_submissions WHERE request_id = ?');
    $select->execute([$body['request_id']]);
    $saved = $select->fetch(PDO::FETCH_ASSOC);
    if ($saved['course'] !== 'rsod2026' || $saved['lecture'] !== 'final-lab10' ||
        $saved['email'] !== $email || $saved['answers'] !== $encoded) {
        $db->rollBack(); exam_error(409, 'request_id_conflict');
    }
    $db->commit();
    echo json_encode(['ok' => true, 'id' => (int)$saved['id'], 'submitted_at' => $saved['submitted_at'],
        'closed_score' => $score, 'closed_max' => $maxScore, 'manual_status' => 'pending']);
} catch (Throwable $error) {
    if (isset($db) && $db->inTransaction()) { $db->rollBack(); }
    error_log('RSOD final exam submission failed: ' . $error->getMessage());
    exam_error(503, 'save_unavailable');
}

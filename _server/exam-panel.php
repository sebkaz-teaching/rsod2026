<?php
// Included only from the existing Basic-Auth-protected results.php route.
declare(strict_types=1);
if (!defined('EXAM_PANEL_ENTRY')) { http_response_code(404); exit; }
$teacher = $_SERVER['REMOTE_USER'] ?? $_SERVER['PHP_AUTH_USER'] ?? '';
if (!is_string($teacher) || $teacher === '') { http_response_code(403); exit('Panel wymaga logowania prowadzącego.'); }
if ($_SERVER['REQUEST_METHOD'] !== 'GET') { http_response_code(405); exit; }
header('Cache-Control: no-store');
header('X-Frame-Options: DENY');
$group = $_GET['group'] ?? '';
$date = $_GET['date'] ?? '';
if (!is_string($group) || !in_array($group, ['', '1', '2', '3'], true) || !is_string($date)) {
    http_response_code(422); exit('Niepoprawny filtr.');
}
if ($date !== '') {
    $parsed = DateTimeImmutable::createFromFormat('!Y-m-d', $date);
    if (!$parsed || $parsed->format('Y-m-d') !== $date) { http_response_code(422); exit('Niepoprawna data.'); }
}
$query = rsod_db()->prepare("SELECT * FROM assignment_submissions
    WHERE course = 'rsod2026' AND lecture = 'final-lab10' ORDER BY id DESC");
$query->execute();
$rows = [];
foreach ($query->fetchAll(PDO::FETCH_ASSOC) as $row) {
    $answers = json_decode($row['answers'], true);
    if (!is_array($answers)) { continue; }
    $time = (new DateTimeImmutable($row['submitted_at']))->setTimezone(new DateTimeZone('Europe/Warsaw'));
    if (($group !== '' && ($answers['group'] ?? '') !== $group) ||
        ($date !== '' && $time->format('Y-m-d') !== $date)) { continue; }
    $row['exam_answers'] = $answers;
    $row['local_time'] = $time->format('Y-m-d H:i:s');
    $rows[] = $row;
}
function exam_h(mixed $value): string {
    return htmlspecialchars(is_scalar($value) ? (string)$value : '', ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}
?>
<!doctype html><html lang="pl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>RSOD — test końcowy, kod do ręcznej oceny</title>
<style>body{font:15px/1.5 system-ui;margin:24px;color:#203247;background:#f4f6fa}nav a{margin-right:16px}article{padding:20px;margin:18px 0;background:#fff;border:1px solid #ccd8e4;border-radius:10px}pre{white-space:pre;overflow:auto;max-height:40rem;background:#eef2f8;padding:14px;tab-size:4}label,button{margin:6px}input,select,button{font:inherit;padding:8px}summary{cursor:pointer;font-weight:650}small{display:block;color:#53647c}</style>
</head><body>
<nav><a href="results.php">Testy</a><a href="results.php?view=assignments">Prace opisowe</a><a href="results.php?view=labs&amp;course=rsod2026">Zaliczenia RSOD</a><a href="results.php?view=exam">Test końcowy RSOD</a></nav>
<h1>RSOD — test końcowy</h1>
<p><strong>Punktacja automatyczna obejmuje tylko pytania zamknięte.</strong> SQL (8 pkt), PL/pgSQL (10 pkt) i testy (4 pkt) wymagają ręcznej oceny. Zapis pracy nie jest zaliczeniem; panel nie nadaje automatycznej oceny końcowej.</p>
<form method="get"><input type="hidden" name="view" value="exam"><label>Grupa: <select name="group"><option value="">Wszystkie</option><?php foreach (['1','2','3'] as $g): ?><option value="<?= $g ?>" <?= $g === $group ? 'selected' : '' ?>><?= $g ?></option><?php endforeach; ?></select></label><label>Data: <input type="date" name="date" value="<?= exam_h($date) ?>"></label><button>Pokaż</button></form>
<p><?= count($rows) ?> zapisanych wersji. Najnowsza widoczna wersja danego e-maila jest oznaczona poniżej; wcześniejsze wersje zachowano. Czas: Europe/Warsaw.</p>
<?php $seen = []; foreach ($rows as $row): $a = $row['exam_answers']; $latest = !isset($seen[$row['email']]); $seen[$row['email']] = true; ?>
<article><h2><?= exam_h($row['email']) ?> — grupa <?= exam_h($a['group'] ?? '') ?></h2>
<p>Praca #<?= (int)$row['id'] ?> · <?= exam_h($row['local_time']) ?> · <?= $latest ? 'Najnowsza widoczna wersja' : 'Wcześniejsza wersja' ?></p>
<p><strong>Część zamknięta: <?= exam_h($a['closed_score'] ?? '') ?> / <?= exam_h($a['closed_max'] ?? '') ?> pkt.</strong> Kod: do ręcznej oceny.</p>
<details><summary>Otwórz kod i odpowiedzi</summary>
<?php foreach (['sql_code'=>'SQL — maks. 8 pkt', 'plpgsql_code'=>'PL/pgSQL — maks. 10 pkt', 'test_code'=>'Próby i uzasadnienie — maks. 4 pkt'] as $field=>$label): ?>
<h3><?= $label ?></h3><pre><code><?= exam_h($a[$field] ?? '') ?></code></pre>
<?php endforeach; ?>
<h3>Odpowiedzi zamknięte — stałe identyfikatory opcji</h3><pre><?= exam_h($a['closed_answers'] ?? '') ?></pre>
<small>Kod jest wyświetlany jako tekst. Serwer zapisu go nie wykonuje.</small></details></article>
<?php endforeach; ?>
<?php if (!$rows): ?><p>Brak prac dla wybranych filtrów.</p><?php endif; ?>
</body></html>

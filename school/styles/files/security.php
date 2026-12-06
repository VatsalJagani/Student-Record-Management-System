<?php
/* Shared security helpers. Included by db_connect.php and the footers. */

if (!function_exists('h')) {
	/* Escape a value for HTML text and attributes. */
	function h($value)
	{
		return htmlspecialchars((string) $value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
	}

	/* Encode a value as a JavaScript string literal, safe inside <script>. */
	function js($value)
	{
		return json_encode((string) $value, JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT | JSON_INVALID_UTF8_SUBSTITUTE);
	}

	/*
	 * Stop other websites from submitting forms to this app (cross-site request forgery).
	 * Browsers send an Origin header with cross-site POSTs; it must match this server.
	 */
	function require_same_origin()
	{
		if (($_SERVER['REQUEST_METHOD'] ?? 'GET') !== 'POST') {
			return;
		}
		if (isset($_SERVER['HTTP_ORIGIN'])) {
			$source = $_SERVER['HTTP_ORIGIN'];
		} elseif (isset($_SERVER['HTTP_REFERER'])) {
			$source = $_SERVER['HTTP_REFERER'];
		} else {
			return; // no header: not a cross-site request from a browser
		}
		$host = parse_url($source, PHP_URL_HOST);
		$port = parse_url($source, PHP_URL_PORT);
		$origin = $host . ($port ? ':' . $port : '');
		if (!$host || strcasecmp($origin, $_SERVER['HTTP_HOST'] ?? '') !== 0) {
			http_response_code(403);
			exit('Request blocked: it did not come from this application.');
		}
	}

	/* Basic security headers for every page. */
	if (!headers_sent()) {
		header('X-Content-Type-Options: nosniff');
		header('X-Frame-Options: DENY');
		header('Referrer-Policy: same-origin');
	}
}

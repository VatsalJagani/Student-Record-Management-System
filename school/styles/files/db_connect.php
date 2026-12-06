<?php
	require_once __DIR__ . '/security.php';
	require_same_origin();

	// XAMPP defaults. Set these environment variables to use another database account.
	$servername = getenv('SRMS_DB_HOST') ?: "localhost";
	$username = getenv('SRMS_DB_USER') ?: "root";
	$password = getenv('SRMS_DB_PASSWORD') ?: "";

	try {
		$dbhandler = new PDO("mysql:host=$servername;dbname=student_db", $username, $password);
		// set the PDO error mode to exception
		$dbhandler->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
		// use real prepared statements
		$dbhandler->setAttribute(PDO::ATTR_EMULATE_PREPARES, false);
	}
	catch(PDOException $e){
		$msg = '  Error in database connection  ';
	}
?>

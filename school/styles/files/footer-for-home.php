<?php require_once __DIR__ . '/security.php'; ?>
<!--School software for store records of students
		Developer - Vatsal Jagani
					vatsaljagani@gmail.com
-->
<div class="w3-red" style="position:fixed;bottom:0;right:0;width:87%;text-align:right;padding-right:20px;">
	       	
			<?php
                if(isset($_GET['msg']))
                {
                    echo '</br>'.h($_GET['msg']).'</br>';
                }
                ?>
				
</div>
		<footer class="w3-black w3-container">
			<div class="w3-center w3-xxlarge w3-text-white">Contact Us</div>
			<div class="w3-text-aqua">Author : Vatsal Jagani<br/>Email : vatsaljagani85@gmail.com</div>
		</footer>
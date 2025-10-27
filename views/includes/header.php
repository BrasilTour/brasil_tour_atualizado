<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="../public/css/home.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
</head>
<body>
<!--HEADER-->
    <header class="header-principal">
        <div class="header-logo">
            <img  id="logo-img" src="../public/img/logo.png" alt="BrasilTour Logo" >
            <div class="logo-texto">
                <span class="header-titulo">BrasilTour</span>
                <small class="logo-subtitulo">Explore o Brasil!</small>
            </div>
        </div>
<nav class="nav-principal">
    <ul class="lista-nav">
        <li class="item-nav"><a href="index.php" class="link-nav"><i class="fas fa-home icone-nav"></i> Home</a></li>
        
        <li class="item-nav dropdown-menu">
            <a href="#" class="link-nav dropdown-toggle"><i class="fas fa-mountain"></i> Aventuras </i></a>
            <div class="dropdown-conteudo">
                <a href="index.php?route=passeios" class="link-dropdown"><i class="fas fa-map-marker-alt icone-dropdown"></i> Passeios & Lazer</a>
                <a href="index.php?route=calmaria" class="link-dropdown"><i class="fas fa-water icone-dropdown"></i> Águas & Calmaria</a>
                <a href="index.php?route=historico" class="link-dropdown"><i class="fas fa-building icone-dropdown"></i> Turismo Histórico</a>
                <a href="index.php?route=roteiros" class="link-dropdown"><i class="fas fa-star icone-dropdown"></i> Roteiro Personalizado</a>
            </div>
        </li>
        
        <li class="item-nav dropdown-menu">
            <a href="#" class="link-nav dropdown-toggle"><i class="fas fa-tags iconte-seta"></i> Ofertas</a>
            <div class="dropdown-conteudo">
                <a href="index.php?route=promocoes" class="link-dropdown"><i class="fas fa-percentage icone-dropdown"></i> Promoções</a>
                <a href="index.php?route=contato" class="link-dropdown"><i class="fas fa-envelope icone-dropdown"></i> Contato</a>
            </div>
        </li>
    </ul>
</nav>

        <div class="bloco-usuario">
            <span class="texto-ola">Olá, Brasil</span>
            <a href="index.php?route=admin/login"> <button class="btn-sair"><i class="fas fa-sign-out-alt icone-btn"></i> Sair</button></a> 
        </div>
</header>
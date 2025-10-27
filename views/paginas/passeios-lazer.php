<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Passeios e Lazer - BrasilTour</title>
    <link rel="stylesheet" href="../public/css/style.css">
    <link rel="stylesheet" href="../public/css/passeios-lazer.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="corpo-pagina">

<!--HEADER-->
<?php require '../views/includes/header.php'; ?>

<!--MAIN-->
<main class="Part-Principal">
        
        <section class="secao-hero box-aqui">
            <h1 class="titulo-pagina">Passeios & Lazer Urbano</h1>
            <p class="Paragrafo descricao-hero">
                A face mais vibrante das cidades. De parques de diversões e festivais a restaurantes
                e ruas de artesanato, a diversão está garantida.
            </p>
        </section>
        
        <section class="secao-conteudo">
            
            <div class="Part-A esquerda-inspiracao">
                <div class="box-aqui card inspira-box-1">
                    <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                    
                    <div class="div-separa item-inspira card-hover-efeito">
                        <img src="../public/img/beto-carrero.jpg" alt="Beto Carrero" class="img-card-efeito">
                        <div class="texto-card-efeito">
                            <p class="Paragrafo label-img">Parque Temático (SC)</p>
                        </div>
                    </div>
                    
                    <div class="div-separa item-inspira card-hover-efeito">
                        <img src="../public/img/jardim-botanico.jpg" alt="Jardim Botânico" class="img-card-efeito">
                        <div class="texto-card-efeito">
                            <p class="Paragrafo label-img">Jardim Botânico (PR)</p>
                        </div>
                    </div>

                    <div class="div-separa item-inspira card-hover-efeito">
                        <img src="../public/img/hot-park.jpg" alt="Hot Park" class="img-card-efeito">
                        <div class="texto-card-efeito">
                            <p class="Paragrafo label-img">Parque Aquático (GO)</p>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="Part-B centro-conteudo">
                
                <div class="box-aqui card">
                    <h3 class="Paragrafo titulo-card">Por que escolher Passeios & Lazer?</h3>
                    <p class="Paragrafo texto-explicacao">
                        A cidade pulsa com vida e diversão! Escolher um roteiro de lazer urbano significa mergulhar em um mundo de entretenimento,
                        gastronomia e cultura pop. É a oportunidade perfeita para criar memórias divertidas, descobrir novos sabores e sentir a
                        energia contagiante dos centros urbanos.
                    </p>
                </div>

                
            <?php
            $filtro_titulo = "Passeios & Lazer";
            $filtro_valor = "Passeios e Lazer";
            $placeholder_destino = "Ex: Shopping, gastronomia, parques, vida noturna";
            require '../views/includes/form-roteiro.php';
            ?>
            </div>

            <div class="Part-C direita-inspiracao">
                <div class="box-aqui card inspira-box-2">
                    <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                    
                    <div class="div-separa item-inspira card-hover-efeito">
                        <img src="../public/img/oscar-niemeyer.jpg" alt="Oscar Niemeyer" class="img-inspira img-card-efeito">
                        <div class="texto-card-efeito">
                            <p class="Paragrafo label-img">Arquitetura (PR)</p>
                        </div>
                    </div>

                    <div class="div-separa item-inspira card-hover-efeito">
                        <img src="../public/img/teatro-sp.jpg" alt="Teatro SP" class="img-inspira img-card-efeito">
                        <div class="texto-card-efeito">
                            <p class="Paragrafo label-img">Espetáculos (SP)</p>
                        </div>
                    </div>

                    <div class="div-separa item-inspira card-hover-efeito">
                        <img src="../public/img/gruta.jpg" alt="Gruta" class="img-inspira img-card-efeito">
                        <div class="texto-card-efeito">
                            <p class="Paragrafo label-img">Natureza & Mistério (MS)</p>
                        </div>
                    </div>
                </div>
            </div>

        </section>
        
    </main>

<!-- FINAL -->
 <?php require '../views/includes/footer.php'; ?>

<script src="../public/js/global-script.js"></script>
</body>
</html>
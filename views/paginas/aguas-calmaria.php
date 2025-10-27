<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Águas & Calmaria - BrasilTour</title>
    <link rel="stylesheet" href="../public/css/style.css">
    <link rel="stylesheet" href="../public/css/aguas-calmaria.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="corpo-pagina">

<!--HEADER-->
<?php require __DIR__ . '/../includes/header.php'; ?>

<!--MAIN-->
<main class="Part-Principal">
        
    <section class="secao-hero box-aqui"> 
        <div class="titulo-pagina-agua">Águas & Calmaria</div>
        <div class="descricao-hero-agua">
            <p class="Paragrafo">
                Encontre paz e aventura em destinos de águas cristalinas. 
                Explore praias paradisíacas, cachoeiras secretas, rios serenos e mergulhe em piscinas naturais.
            </p>
        </div>
    </section>
        
    <section class="secao-conteudo">
            
        <div class="Part-A esquerda-inspiracao">
            <div class="box-aqui card inspira-box-1">
                <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                
                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/img/ilha-grande.jpg" alt="ilha-grande Rj" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Bahia (BA)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/Costa-do-Cacau.jpg" alt="Boipeba" class="img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Amazônia (AM)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/Angra-dos-reis.jpg" alt="Ipanema" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Ipanema, Rio de Janeiro (RJ)</p>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="Part-B centro-conteudo">
            
            <div class="box-aqui card">
                <h3 class="Paragrafo titulo-card">Por que escolher Águas & Calmaria?</h3>
                <p class="Paragrafo texto-explicacao">
                    Conecte-se com a serenidade e a força da natureza. Roteiros de águas e 
                    calmaria são perfeitos para recarregar as energias, se aventurar em paisagens deslumbrantes e encontrar momentos de paz. 
                    Ideal para quem busca relaxamento e contato genuíno com o meio ambiente.
                </p>
            </div>

            <?php
            // Define as variáveis para o formulário reutilizável
            $filtro_titulo = "Águas & Calmaria";
            $filtro_valor = "Aguas e Calmaria";
            $filtro_descricao = "Encontre destinos com praias, cachoeiras, rios e piscinas naturais";
            $placeholder_destino = "Ex: Locais com água & mar, praias tranquilas, cachoeiras";
            
            // Inclui o formulário reutilizável
            require __DIR__ . '/../includes/form-roteiro.php';
            ?>

        </div>

        <div class="Part-C direita-inspiracao">
            <div class="box-aqui card inspira-box-2">
                <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                
                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/japalão.jpg" alt="Florianópolis" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Armação, Florianópolis (SC)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/img/raphael-nogueira-d7gjwpfNjOk-unsplash.jpg" alt="Rio de Janeiro" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Rio de janeiro (RJ)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/cachoeira1.jpg" alt="Salvador" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Praia Farol de Itapoã - Salvador, Bahia (BA)</p>
                    </div>
                </div>
            </div>
        </div>

    </section>
        
</main>

<!-- FOOTER -->
<?php require __DIR__ . '/../includes/footer.php'; ?>

<script src="/js/global-script.js"></script>
</body>
</html>
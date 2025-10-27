<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Turismo Histórico - BrasilTour</title>
    <link rel="stylesheet" href="../public/css/style.css">
    <link rel="stylesheet" href="../public/css/turismo-historico.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <script src="https://cdn.tailwindcss.com"></script>
    
    <style>
        /* Estilos do formulário para coexistir com o CSS Puro */
        .card-tailwind { /* Usado apenas no bloco do formulário para dar o estilo de sombra/borda */
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.5);
            border: 1px solid #e5e7eb; 
        }
        .input-style { /* Estilo dos inputs */
            padding: 0.75rem 1rem; border: 1px solid #d1d5db; border-radius: 0.375rem;
            width: 100%; transition: border-color 0.15s ease-in-out;
        }
        .input-style:focus {
            border-color: #1e40af; box-shadow: 0 0 0 1px #1e40af; outline: none;
        }
        .gradient-button { /* Estilo do botão */
            background-image: linear-gradient(to right, #1e40af, #10b981); 
            transition: opacity 0.2s ease-in-out;
        }
        .gradient-button:hover { opacity: 0.9; }
    </style>
</head>
<body class="corpo-pagina">

<!--HEADER-->
<?php require '../views/includes/header.php'; ?>

<!--MAIN-->
<main class="Part-Principal">
        
    <section class="secao-hero box-aqui"> 

        <div class="titulo-pagina-historico">Turismo Histórico</div>
        <div class="descricao-hero-historico">
            <p class="Paragrafo">
                Viaje pela história do Brasil. Descubra museus fascinantes, memoriais importantes e locais que foram palco de grandes acontecimentos.
            </p>
        </div>

    </section>
    
    <section class="secao-conteudo">
        
        <div class="Part-A esquerda-inspiracao">
            <div class="box-aqui card inspira-box-1">
                <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                
                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/img/mariana.jpg" alt="Centro Histórico de Salvador" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Pelourinho, Salvador (BA)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/img/hist-9.jpg" alt="Tiradentes Minas Gerais" class="img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Tiradentes, Minas Gerais (MG)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/teatro-roteiros2.jpg" alt="Igreja Colonial" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Ouro Preto, Minas Gerais (MG)</p>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="Part-B centro-conteudo">
            
            <div class="box-aqui card">
                <h3 class="Paragrafo titulo-card">Por que escolher Turismo Histórico?</h3>
                <p class="Paragrafo texto-explicacao">
                    Cada rua e cada prédio contam uma história. Optar pelo turismo histórico é uma forma enriquecedora de viajar, compreendendo o passado que moldou o presente. É uma jornada de conhecimento, cultura e descobertas que transformam sua visão sobre o país.
                </p>
            </div>

            <?php
            // Define as variáveis para o formulário reutilizável
           $filtro_titulo = "Turismo Histórico";
           $filtro_valor = "Turismo Historico";
           $placeholder_destino = "Ex: Museus, monumentos, arquitetura antiga";
           require '../views/includes/form-roteiro.php';
            ?>

            </div>
        </div>

        <div class="Part-C direita-inspiracao">
            <div class="box-aqui card inspira-box-2">
                <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                
                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/catedral.jpg" alt="Museu de Arte de São Paulo" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">MASP, São Paulo (SP)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/centro-historico.jpg" alt="Ruínas de São Miguel das Missões" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">São Miguel das Missões (RS)</p>
                    </div>
                </div>

                <div class="div-separa item-inspira card-hover-efeito">
                    <img src="../public/opcionais/carruagem.jpg" alt="Forte de Copacabana" class="img-inspira img-card-efeito">
                    <div class="texto-card-efeito">
                        <p class="Paragrafo label-img">Fortaleza de São José, Macapá (AP)</p>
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
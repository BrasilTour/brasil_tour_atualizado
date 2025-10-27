<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Roteiros Personalizados</title>
    <link rel="stylesheet" href="../public/css/style.css">
    <link rel="stylesheet" href="../public/css/roteiros-personalizados.css">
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

        /* NOVOS ESTILOS DE HOVER APLICADOS AOS ITENS DE INSPIRAÇÃO */
        .item-inspira {
            /* Adiciona o position relative para que o label-img (absolute) funcione */
            position: relative;
            cursor: pointer;
            overflow: hidden; /* Garante que o zoom da imagem não 'estoure' a borda do item */
        }
        .item-inspira:hover {
             /* Efeito de sombra ao passar o mouse para destacar o card */
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.2); 
        }

        .label-img { /* Estilo do texto que aparece no hover */
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            background: rgba(0, 0, 0, 0.6);
            color: white;
            padding: 8px;
            margin: 0;
            font-size: 0.9em;
            text-align: center;
            /* O 'display: none' no CSS puro é sobrescrito pelo 'group-hover:block' do Tailwind */
        }

    </style>
</head>
<body class="corpo-pagina">

<!--HEADER-->
<?php require '../views/includes/header.php'; ?>

<!--MAIN-->
<main class="Part-Principal">
    
    <section class="secao-hero box-aqui"> 

        <div class="titulo-pagina-historico">Seu Roteiro, Suas Regras!</div>
        <div class="descricao-hero-historico">
            <p class="Paragrafo">
                Aqui, a imaginação é o limite. Diga-nos para onde quer ir e o que sonha em fazer, ou conte-nos seu interesse de vamos achar algo perfeito para seus gostos! 
            </p>
        </div>

    </section>
    
    <section class="secao-conteudo">
        
        <div class="Part-A esquerda-inspiracao">
            <div class="box-aqui card inspira-box-1">
                <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                
                <div class="div-separa item-inspira group">
                    <img src="../public/opcionais/clube-curitiba.jpeg" alt="Centro Histórico de Salvador" class="img-inspira group-hover:scale-105 transition duration-300">
                    <p class="Paragrafo label-img group-hover:block">Pelourinho, Salvador (BA)</p>
                </div>
                
                <div class="div-separa item-inspira group">
                    <img src="../public/img/chapada-dos-veadeiros.png" alt="Tiradentes Minas Gerais" class="group-hover:scale-105 transition duration-300">
                    <p class="Paragrafo label-img group-hover:block">Tiradentes, Minas Gerais (MG)</p>
                </div>
                
                <div class="div-separa item-inspira group">
                    <img src="../public/img/opera-de-arame.png" alt="Igreja Colonial" class="img-inspira group-hover:scale-105 transition duration-300">
                    <p class="Paragrafo label-img group-hover:block">Ouro Preto, Minas Gerais (MG)</p>
                </div>
            </div>
        </div>
        
        <div class="Part-B centro-conteudo">
            
            <div class="box-aqui card">
                <h3 class="Paragrafo titulo-card">Por que escolher Personalizado?</h3>
                <p class="Paragrafo texto-explicacao">
                    A viagem dos seus sonhos não está em um pacote pronto. Ela está na sua imaginação. Um roteiro personalizado oferece liberdade total para criar uma experiência única, que atenda a todos os seus desejos, no seu tempo e do seu jeito. É a forma definitiva de viajar.
                </p>
            </div>

            <?php
            // Define as variáveis para o formulário reutilizável
            $filtro_titulo = "Roteiro Personalizado";
            $filtro_valor = "Roteiro Personalizado";
            $placeholder_destino = "Ex: Mistura de experiências, aventura + cultura";
            require '../views/includes/form-roteiro.php';
            ?>

        </div>

        <div class="Part-C direita-inspiracao">
            <div class="box-aqui card inspira-box-2">
                <h4 class="padrao-letra"><i class="fas fa-camera cam"></i> Inspire-se</h4>
                
                <div class="div-separa item-inspira group">
                    <img src="../public/opcionais/teatro-roteiros.jpg" alt="Museu de Arte de São Paulo" class="img-inspira group-hover:scale-105 transition duration-300">
                    <p class="Paragrafo label-img group-hover:block">MASP, São Paulo (SP)</p>
                </div>
                
                <div class="div-separa item-inspira group">
                    <img src="../public/img/sao-joao-del-rei.png" alt="Ruínas de São Miguel das Missões" class="img-inspira group-hover:scale-105 transition duration-300">
                    <p class="Paragrafo label-img group-hover:block">São Miguel das Missões (RS)</p>
                </div>
                
                <div class="div-separa item-inspira group">
                    <img src="../public/img/olinda.png" alt="Forte de Copacabana" class="img-inspira group-hover:scale-105 transition duration-300">
                    <p class="Paragrafo label-img group-hover:block">Fortaleza de São José, Macapá (AP)</p>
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
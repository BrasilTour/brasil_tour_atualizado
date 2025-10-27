<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Entre em Contato!</title>
    <link rel="stylesheet" href="style.css">
    <link rel="stylesheet" href="../public/css/contato2.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
  <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
</head>
<body>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700&display=swap');
    </style>
    
<!--HEADER-->
<?php require '../views/includes/header.php'; ?>

    <!--Fale conosco-->
        <div id="pagina-contato">

        <section class="secao-topo">
            <h1 class="titulo-principal">Fale Conosco</h1>
            <p class="descricao">Tem alguma dúvida ou quer planejar sua próxima viagem? <br> Estamos aqui para ajudar.</p>
        </section>

        <div id="grid-principal">

            <section class="info-contato-container">
                <h2>Informações de Contato</h2>

                <div class="item-contato-flex">
                    <div class="icone-circulo azul-claro">
                        <span class="icone-contato">✉️</span>
                    </div>
                    <div>
                        <p class="titulo-item">Email</p>
                        <p class="detalhe-item">contato@brasiltour.com</p>
                    </div>
                </div>

                <div class="item-contato-flex">
                    <div class="icone-circulo azul-claro">
                        <span class="icone-contato">📞</span>
                    </div>
                    <div>
                        <p class="titulo-item">Telefone</p>
                        <p class="detalhe-item">(11) 9999-9999</p>
                    </div>
                </div>
                
                <div class="item-contato-flex">
                    <div class="icone-circulo azul-claro">
                        <span class="icone-contato">📍</span>
                    </div>
                    <div>
                        <p class="titulo-item">Endereço</p>
                        <p class="detalhe-item">Av. Paulista, 1000, São Paulo - SP</p>
                    </div>
                </div>

            </section>

            <!--trem de envar a mensagem-->
            <section class="form-contato-container">
                <h2>Envie sua mensagem</h2>
                
                <form class="formulario-flex">
                    <input type="text" placeholder="Nome completo" required>
                    <input type="email" placeholder="Seu melhor email" required>
                    <input type="tel" placeholder="Telefone (opcional)">
                    
                    <select class="campo-select">
                        <option value="" disabled selected>Qual seu interesse?</option>
                        <option>Pacotes de Viagem</option>
                        <option>Hospedagem</option>
                        <option>Outro Assunto</option>
                    </select>

                    <textarea placeholder="Assunto"></textarea>
                    
                    <textarea placeholder="Sua mensagem..."></textarea>
                    
                    <button type="submit" class="botao-enviar-final">
                        <span class="icone-aviao">✈︎</span> Enviar Mensagem
                    </button>
                </form>

            </section>

        </div>

    </div>

<?php require '../views/includes/footer.php'; ?>


    

</body>
</html>
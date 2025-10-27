<?php
if (!isset($roteiro_detalhe)) {
    die("Erro: Roteiro não foi gerado corretamente.");
}

$nomeRoteiro = $roteiro_detalhe->getNomeRoteiro();
$descricao = $roteiro_detalhe->getDescricao();
$destinos = $roteiro_detalhe->getDestinos();
?>

<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Roteiro Personalizado Gerado! - BrasilTour</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 30px 20px;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            max-width: 1200px;
            margin: 0 auto;
        }
        .header {
            text-align: center;
            margin-bottom: 40px;
            padding-bottom: 30px;
            border-bottom: 3px solid #667eea;
        }
        .header h1 {
            color: #667eea;
            font-size: 36px;
            font-weight: 700;
            margin-bottom: 10px;
        }
        .header .subtitle {
            color: #555;
            font-size: 20px;
            font-weight: 500;
        }
        .descricao-roteiro {
            background: linear-gradient(135deg, #667eea15, #764ba215);
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 30px;
            border-left: 4px solid #667eea;
        }
        .descricao-roteiro p {
            color: #333;
            line-height: 1.8;
            font-size: 16px;
        }
        .destinos-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 25px;
            margin-bottom: 40px;
        }
        .destino-card {
            background: #f8f9fa;
            border: 2px solid #e9ecef;
            padding: 25px;
            border-radius: 15px;
            transition: all 0.3s;
            position: relative;
            overflow: hidden;
        }
        .destino-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.15);
            border-color: #667eea;
        }
        .destino-numero {
            position: absolute;
            top: 15px;
            right: 15px;
            background: #667eea;
            color: white;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 18px;
        }
        .destino-card h3 {
            color: #333;
            font-size: 20px;
            margin-bottom: 15px;
            font-weight: 600;
            padding-right: 50px;
        }
        .info-item {
            display: flex;
            align-items: flex-start;
            margin-bottom: 10px;
            font-size: 14px;
            color: #555;
        }
        .info-item .icon {
            margin-right: 8px;
            font-size: 16px;
            min-width: 20px;
        }
        .descricao-destino {
            background: white;
            padding: 15px;
            border-radius: 8px;
            margin: 15px 0;
            font-size: 14px;
            line-height: 1.6;
            color: #666;
        }
        .custo-info {
            background: linear-gradient(135deg, #10b981, #059669);
            color: white;
            padding: 15px;
            border-radius: 10px;
            margin-top: 15px;
        }
        .custo-base {
            text-decoration: line-through;
            opacity: 0.7;
            font-size: 14px;
        }
        .custo-final {
            font-size: 22px;
            font-weight: 700;
            margin-top: 5px;
        }
        .decorador-info {
            font-size: 12px;
            margin-top: 8px;
            opacity: 0.9;
        }
        .tags {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-top: 12px;
        }
        .tag {
            background: #667eea;
            color: white;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
        }
        .resumo {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 30px;
            border-radius: 15px;
            text-align: center;
        }
        .resumo h2 {
            font-size: 28px;
            margin-bottom: 15px;
        }
        .resumo .custo-total {
            font-size: 48px;
            font-weight: 800;
            margin: 20px 0;
        }
        .resumo .info-adicional {
            font-size: 16px;
            opacity: 0.9;
            line-height: 1.6;
        }
        .btn-voltar {
            display: inline-block;
            background: white;
            color: #667eea;
            padding: 15px 40px;
            border-radius: 50px;
            text-decoration: none;
            font-weight: 600;
            font-size: 16px;
            margin-top: 20px;
            transition: all 0.3s;
        }
        .btn-voltar:hover {
            transform: scale(1.05);
            box-shadow: 0 10px 20px rgba(255, 255, 255, 0.3);
        }
        @media (max-width: 768px) {
            .destinos-grid {
                grid-template-columns: 1fr;
            }
            .container {
                padding: 20px;
            }
            .header h1 {
                font-size: 28px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🎉 Roteiro Personalizado Gerado!</h1>
            <p class="subtitle"><?php echo htmlspecialchars($nomeRoteiro); ?></p>
        </div>
        
        <div class="descricao-roteiro">
            <p><strong>📋 Descrição:</strong> <?php echo nl2br(htmlspecialchars($descricao)); ?></p>
        </div>
        
        <h2 style="color: #333; font-size: 24px; margin-bottom: 20px; font-weight: 600;">
            🗺️ Destinos Sugeridos (<?php echo count($destinos); ?> cidades)
        </h2>

        <div class="destinos-grid">
            <?php 
            $custoTotalEstimado = 0;
            $ordem = 1;
            
            foreach ($destinos as $destino): 
                $custoDiarioBase = $destino->getPrecoDiaria();
                $custoDiarioDecorado = $destino->getCusto();
                $custoTotalEstimado += $custoDiarioDecorado;
                $extrasInfo = method_exists($destino, 'getDescricaoExtra') ? $destino->getDescricaoExtra() : '';
                
                // Extrai informações dos decoradores se existirem
                $melhorEpoca = method_exists($destino, 'getMelhorEpoca') ? $destino->getMelhorEpoca() : null;
                $numPessoas = method_exists($destino, 'getNumeroIdealPessoas') ? $destino->getNumeroIdealPessoas() : null;
                $duracao = method_exists($destino, 'getDuracaoRecomendadaDias') ? $destino->getDuracaoRecomendadaDias() : null;
                $tags = method_exists($destino, 'getTags') ? $destino->getTags() : [];
            ?>
                <div class="destino-card">
                    <div class="destino-numero"><?php echo $ordem++; ?></div>
                    
                    <h3><?php echo htmlspecialchars($destino->getNome()); ?></h3>
                    
                    <div class="info-item">
                        <span class="icon">📍</span>
                        <span><strong>Local:</strong> <?php echo htmlspecialchars($destino->getCidade() ?? 'N/A'); ?> - <?php echo htmlspecialchars($destino->getEstado() ?? 'N/A'); ?></span>
                    </div>
                    
                    <div class="info-item">
                        <span class="icon">🎯</span>
                        <span><strong>Categoria:</strong> <?php echo htmlspecialchars($destino->getFiltroRecomendacao()); ?></span>
                    </div>
                    
                    <?php if ($melhorEpoca): ?>
                    <div class="info-item">
                        <span class="icon">📅</span>
                        <span><strong>Melhor época:</strong> <?php echo htmlspecialchars($melhorEpoca); ?></span>
                    </div>
                    <?php endif; ?>
                    
                    <?php if ($numPessoas): ?>
                    <div class="info-item">
                        <span class="icon">👥</span>
                        <span><strong>Ideal para:</strong> <?php echo $numPessoas; ?> <?php echo $numPessoas === 1 ? 'pessoa' : 'pessoas'; ?></span>
                    </div>
                    <?php endif; ?>
                    
                    <?php if ($duracao): ?>
                    <div class="info-item">
                        <span class="icon">⏱️</span>
                        <span><strong>Duração recomendada:</strong> <?php echo $duracao; ?> <?php echo $duracao === 1 ? 'dia' : 'dias'; ?></span>
                    </div>
                    <?php endif; ?>
                    
                    <div class="descricao-destino">
                        <?php echo nl2br(htmlspecialchars($destino->getDescricao())); ?>
                    </div>
                    
                    <?php if (!empty($tags)): ?>
                    <div class="tags">
                        <?php foreach ($tags as $tag): ?>
                            <span class="tag">#<?php echo htmlspecialchars($tag); ?></span>
                        <?php endforeach; ?>
                    </div>
                    <?php endif; ?>
                    
                    <div class="custo-info">
                        <?php if ($custoDiarioDecorado < $custoDiarioBase): ?>
                            <div class="custo-base">De: R$ <?php echo number_format($custoDiarioBase, 2, ',', '.'); ?>/dia</div>
                            <div class="custo-final">💰 Por: R$ <?php echo number_format($custoDiarioDecorado, 2, ',', '.'); ?>/dia</div>
                            <div class="decorador-info"><?php echo htmlspecialchars($extrasInfo); ?></div>
                        <?php else: ?>
                            <div class="custo-final">💰 R$ <?php echo number_format($custoDiarioDecorado, 2, ',', '.'); ?>/dia</div>
                            <?php if ($extrasInfo): ?>
                                <div class="decorador-info"><?php echo htmlspecialchars($extrasInfo); ?></div>
                            <?php endif; ?>
                        <?php endif; ?>
                    </div>
                </div>
            <?php endforeach; ?>
        </div>
        
        <div class="resumo">
            <h2>📊 Resumo do Roteiro</h2>
            <div class="custo-total">R$ <?php echo number_format($custoTotalEstimado, 2, ',', '.'); ?></div>
            <div class="info-adicional">
                <p><strong>Custo total estimado por dia</strong></p>
                <p>Somando todos os destinos sugeridos</p>
                <p style="margin-top: 15px; font-size: 14px;">
                    ℹ️ Este valor é uma estimativa baseada nos destinos selecionados. 
                    O custo final pode variar de acordo com a época do ano, serviços adicionais e preferências pessoais.
                </p>
            </div>
            <a href="javascript:history.back()" class="btn-voltar">← Voltar e Fazer Nova Busca</a>
        </div>
    </div>
</body>
</html>
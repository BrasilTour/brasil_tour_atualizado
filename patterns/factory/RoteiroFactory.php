<?php
namespace BrasilPag\Patterns\Factory;

use BrasilPag\Models\Roteiro;
use BrasilPag\Patterns\Decorator\DestinoComTags;
use BrasilPag\Patterns\Decorator\DestinoComDesconto;
use BrasilPag\Patterns\Decorator\DestinoComInfoAdicional;

/**
 * PADRÃO FACTORY - Fábrica de Roteiros
 * 
 * Centraliza a criação de objetos Roteiro.
 * Aplica decoradores nos destinos baseado em regras de negócio.
 */
class RoteiroFactory {
    
    /**
     * Cria um roteiro básico
     * 
     * @param string $titulo - Título do roteiro
     * @param array $destinos - Array de objetos Destino
     * @return Roteiro
     */
    public static function criar(string $titulo, array $destinos): Roteiro {
        $descricao = "Roteiro gerado com base no filtro {$titulo}.";
        return new Roteiro($titulo, $descricao, $destinos);
    }
    
    /**
     * Cria um roteiro com destinos decorados
     * Aplica tags, descontos e informações adicionais
     * 
     * @param string $titulo
     * @param array $destinos
     * @param array $preferencias - Preferências do usuário
     * @return Roteiro
     */
    public static function criarComDecorators(
        string $titulo, 
        array $destinos, 
        array $preferencias = []
    ): Roteiro {
        $destinosDecorados = [];
        
        foreach ($destinos as $destino) {
            // Aplica decorator de tags (se houver)
            $tags = self::extrairTagsDoDestino($destino);
            if (!empty($tags)) {
                $destino = new DestinoComTags($destino, $tags);
            }
            
            // Aplica desconto para orçamento econômico
            if (isset($preferencias['orcamento']) && 
                $preferencias['orcamento'] === 'economico') {
                $destino = new DestinoComDesconto(
                    $destino, 
                    15, 
                    'Promoção para Orçamento Econômico'
                );
            }
            
            // Aplica informações adicionais
            $destino = new DestinoComInfoAdicional(
                $destino,
                self::definirMelhorEpoca($destino),
                isset($preferencias['acompanhantes']) ? 
                    (int)$preferencias['acompanhantes'] : null,
                isset($preferencias['duracao_dias']) ? 
                    (int)$preferencias['duracao_dias'] : null
            );
            
            $destinosDecorados[] = $destino;
        }
        
        $descricao = self::gerarDescricaoPersonalizada($titulo, $preferencias);
        
        return new Roteiro($titulo, $descricao, $destinosDecorados);
    }
    
    /**
     * Extrai tags de um destino (simulação - em produção viria do banco)
     */
    private static function extrairTagsDoDestino($destino): array {
        $descricao = strtolower($destino->getDescricao());
        $tags = [];
        
        $mapa = [
            'praia' => 'Praia',
            'cachoeira' => 'Cachoeira',
            'histórico' => 'Histórico',
            'gastronomia' => 'Gastronomia',
            'aventura' => 'Aventura',
            'família' => 'Família',
            'natureza' => 'Natureza'
        ];
        
        foreach ($mapa as $palavra => $tag) {
            if (stripos($descricao, $palavra) !== false) {
                $tags[] = $tag;
            }
        }
        
        return $tags;
    }
    
    /**
     * Define a melhor época para visitar baseado no filtro
     */
    private static function definirMelhorEpoca($destino): string {
        $filtro = $destino->getFiltroRecomendacao();
        
        return match($filtro) {
            'Aguas e Calmaria' => 'Dezembro a Março (Verão)',
            'Turismo Historico' => 'Abril a Setembro (Outono/Inverno)',
            'Passeios e Lazer' => 'Ano todo',
            default => 'Ano todo'
        };
    }
    
    /**
     * Gera descrição personalizada baseada nas preferências
     */
    private static function gerarDescricaoPersonalizada(
        string $titulo, 
        array $preferencias
    ): string {
        $descricao = "Roteiro de {$titulo} personalizado para você.";
        
        if (isset($preferencias['duracao_dias'])) {
            $descricao .= " Duração de {$preferencias['duracao_dias']} dias.";
        }
        
        if (isset($preferencias['acompanhantes'])) {
            $num = $preferencias['acompanhantes'];
            $texto = $num === 1 ? 'viajante' : 'viajantes';
            $descricao .= " Ideal para {$num} {$texto}.";
        }
        
        if (isset($preferencias['orcamento'])) {
            $orcamento = match($preferencias['orcamento']) {
                'economico' => 'orçamento econômico',
                'premium' => 'experiências premium',
                default => 'orçamento moderado'
            };
            $descricao .= " Adaptado para {$orcamento}.";
        }
        
        return $descricao;
    }
}
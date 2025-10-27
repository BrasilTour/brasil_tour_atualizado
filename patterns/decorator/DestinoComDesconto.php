<?php
namespace BrasilPag\Patterns\Decorator;

/**
 * PADRÃO DECORATOR - Adiciona Desconto ao Destino
 * 
 * Decorator concreto que aplica desconto ao custo do destino.
 * Útil para promoções ou preços especiais baseados no orçamento.
 */
class DestinoComDesconto extends DestinoDecorator {
    
    private float $percentualDesconto;
    private string $motivoDesconto;
    
    /**
     * @param DestinoComponent $destino
     * @param float $percentualDesconto - Percentual de desconto (ex: 10 = 10%)
     * @param string $motivoDesconto - Motivo do desconto (ex: "Promoção de Baixa Temporada")
     */
    public function __construct(
        DestinoComponent $destino, 
        float $percentualDesconto, 
        string $motivoDesconto = 'Desconto Especial'
    ) {
        parent::__construct($destino);
        $this->percentualDesconto = $percentualDesconto;
        $this->motivoDesconto = $motivoDesconto;
    }
    
    /**
     * Retorna o custo com desconto aplicado
     */
    public function getCusto(): float {
        $custoOriginal = parent::getCusto();
        $desconto = ($custoOriginal * $this->percentualDesconto) / 100;
        return $custoOriginal - $desconto;
    }
    
    /**
     * Adiciona informação sobre o desconto na descrição extra
     */
    public function getDescricaoExtra(): string {
        $extra = parent::getDescricaoExtra();
        $extra .= sprintf(
            " | 🎉 Desconto: %.0f%% (%s)",
            $this->percentualDesconto,
            $this->motivoDesconto
        );
        return $extra;
    }
    
    /**
     * Retorna o valor do desconto em reais
     */
    public function getValorDesconto(): float {
        $custoOriginal = $this->destino->getCusto();
        return ($custoOriginal * $this->percentualDesconto) / 100;
    }
    
    /**
     * Retorna o percentual de desconto
     */
    public function getPercentualDesconto(): float {
        return $this->percentualDesconto;
    }
}
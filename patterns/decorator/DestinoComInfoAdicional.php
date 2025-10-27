<?php
namespace BrasilPag\Patterns\Decorator;

/**
 * PADRÃO DECORATOR - Adiciona Informações Extras ao Destino
 * 
 * Decorator concreto que adiciona informações como:
 * - Melhor época para visitar
 * - Número ideal de pessoas
 * - Duração recomendada
 */
class DestinoComInfoAdicional extends DestinoDecorator {
    
    private ?string $melhorEpoca;
    private ?int $numeroIdealPessoas;
    private ?int $duracaoRecomendadaDias;
    
    public function __construct(
        DestinoComponent $destino,
        ?string $melhorEpoca = null,
        ?int $numeroIdealPessoas = null,
        ?int $duracaoRecomendadaDias = null
    ) {
        parent::__construct($destino);
        $this->melhorEpoca = $melhorEpoca;
        $this->numeroIdealPessoas = $numeroIdealPessoas;
        $this->duracaoRecomendadaDias = $duracaoRecomendadaDias;
    }
    
    /**
     * Adiciona as informações extras na descrição
     */
    public function getDescricaoExtra(): string {
        $extra = parent::getDescricaoExtra();
        $infos = [];
        
        if ($this->melhorEpoca) {
            $infos[] = "📅 Melhor época: {$this->melhorEpoca}";
        }
        
        if ($this->numeroIdealPessoas) {
            $texto = $this->numeroIdealPessoas === 1 ? 'pessoa' : 'pessoas';
            $infos[] = "👥 Ideal para: {$this->numeroIdealPessoas} {$texto}";
        }
        
        if ($this->duracaoRecomendadaDias) {
            $texto = $this->duracaoRecomendadaDias === 1 ? 'dia' : 'dias';
            $infos[] = "⏱️ Duração recomendada: {$this->duracaoRecomendadaDias} {$texto}";
        }
        
        if (!empty($infos)) {
            $extra .= ' | ' . implode(' | ', $infos);
        }
        
        return $extra;
    }
    
    // Getters individuais
    public function getMelhorEpoca(): ?string {
        return $this->melhorEpoca;
    }
    
    public function getNumeroIdealPessoas(): ?int {
        return $this->numeroIdealPessoas;
    }
    
    public function getDuracaoRecomendadaDias(): ?int {
        return $this->duracaoRecomendadaDias;
    }
}
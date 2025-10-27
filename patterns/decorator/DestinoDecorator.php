<?php
namespace BrasilPag\Patterns\Decorator;

/**
 * PADRÃO DECORATOR - Decorator Base Abstrato
 * 
 * Classe base para todos os decoradores de Destino.
 * Encapsula um DestinoComponent e delega as chamadas para ele.
 */
abstract class DestinoDecorator implements DestinoComponent {
    
    /** @var DestinoComponent O componente sendo decorado */
    protected DestinoComponent $destino;
    
    public function __construct(DestinoComponent $destino) {
        $this->destino = $destino;
    }
    
    // Delega todas as chamadas para o componente encapsulado
    public function getId(): int {
        return $this->destino->getId();
    }
    
    public function getNome(): string {
        return $this->destino->getNome();
    }
    
    public function getDescricao(): string {
        return $this->destino->getDescricao();
    }
    
    public function getPrecoDiaria(): float {
        return $this->destino->getPrecoDiaria();
    }
    
    public function getFiltroRecomendacao(): string {
        return $this->destino->getFiltroRecomendacao();
    }
    
    public function getCidade(): ?string {
        return $this->destino->getCidade();
    }
    
    public function getEstado(): ?string {
        return $this->destino->getEstado();
    }
    
    // Métodos que os decoradores concretos podem sobrescrever
    public function getCusto(): float {
        return $this->destino->getCusto();
    }
    
    public function getDescricaoExtra(): string {
        return $this->destino->getDescricaoExtra();
    }
}
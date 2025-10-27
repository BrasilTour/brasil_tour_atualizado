<?php
namespace BrasilPag\Models;

use BrasilPag\Patterns\Decorator\DestinoComponent;

/**
 * Model Destino - Representa um destino turístico
 * 
 * Implementa DestinoComponent para permitir uso do padrão Decorator
 */
class Destino implements DestinoComponent {
    private int $id;
    private string $nome;
    private string $descricao;
    private float $preco_diaria;
    private string $filtro_recomendacao;
    private ?string $cidade;
    private ?string $estado;

    public function __construct(
        int $id,
        string $nome,
        string $descricao,
        float $preco_diaria,
        string $filtro_recomendacao,
        ?string $cidade = null,
        ?string $estado = null
    ) {
        $this->id = $id;
        $this->nome = $nome;
        $this->descricao = $descricao;
        $this->preco_diaria = $preco_diaria;
        $this->filtro_recomendacao = $filtro_recomendacao;
        $this->cidade = $cidade;
        $this->estado = $estado;
    }

    // Implementação de DestinoComponent
    public function getCusto(): float { 
        return $this->preco_diaria; 
    }
    
    public function getDescricaoExtra(): string { 
        return ''; 
    }

    // Getters tradicionais
    public function getId(): int { return $this->id; }
    public function getNome(): string { return $this->nome; }
    public function getDescricao(): string { return $this->descricao; }
    public function getPrecoDiaria(): float { return $this->preco_diaria; }
    public function getFiltroRecomendacao(): string { return $this->filtro_recomendacao; }
    public function getCidade(): ?string { return $this->cidade; }
    public function getEstado(): ?string { return $this->estado; }
}
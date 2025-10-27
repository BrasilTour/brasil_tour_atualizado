<?php
namespace BrasilPag\Models;

class Roteiro {
    private string $nomeRoteiro;
    private string $descricao;
    private array $destinos;

    public function __construct(string $nomeRoteiro, string $descricao, array $destinos) {
        $this->nomeRoteiro = $nomeRoteiro;
        $this->descricao = $descricao;
        $this->destinos = $destinos;
    }

    public function getNomeRoteiro(): string {
        return $this->nomeRoteiro;
    }

    public function getDescricao(): string {
        return $this->descricao;
    }

    public function getDestinos(): array {
        return $this->destinos;
    }
}

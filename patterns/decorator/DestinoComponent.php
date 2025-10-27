<?php
namespace BrasilPag\Patterns\Decorator;

/**
 * PADRÃO DECORATOR - Interface Component
 * 
 * Define a interface comum para objetos que podem ser decorados.
 * Tanto Destino quanto seus Decoradores implementam esta interface.
 */
interface DestinoComponent {
    
    /**
     * Retorna o custo total (pode incluir extras adicionados por decoradores)
     */
    public function getCusto(): float;
    
    /**
     * Retorna informações extras adicionadas pelos decoradores
     */
    public function getDescricaoExtra(): string;
    
    /**
     * Retorna o ID do destino
     */
    public function getId(): int;
    
    /**
     * Retorna o nome do destino
     */
    public function getNome(): string;
    
    /**
     * Retorna a descrição do destino
     */
    public function getDescricao(): string;
    
    /**
     * Retorna o preço base da diária
     */
    public function getPrecoDiaria(): float;
    
    /**
     * Retorna o filtro de recomendação
     */
    public function getFiltroRecomendacao(): string;
    
    /**
     * Retorna a cidade
     */
    public function getCidade(): ?string;
    
    /**
     * Retorna o estado
     */
    public function getEstado(): ?string;
}
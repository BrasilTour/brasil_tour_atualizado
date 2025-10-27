<?php
namespace BrasilPag\Patterns\Strategy;

/**
 * PADRÃO STRATEGY - Interface
 */

interface RecomendacaoStrategyInterface {
    
    /**
     * Busca destinos baseado no estado e nas preferências do usuário
     * 
     * @param int $idEstado - ID do estado escolhido
     * @param array $preferencias - Dados do formulário (tipo_viagem, orcamento, etc)
     * @return array - Array de objetos Destino
     */
    public function buscar(int $idEstado, array $preferencias): array;
    
    /**
     * Valida se as preferências são compatíveis com este filtro
     * 
     * @param array $preferencias - Dados do formulário
     * @return array - ['valido' => bool, 'mensagem' => string]
     */
    public function validarCompatibilidade(array $preferencias): array;
    
    /**
     * Retorna o nome do filtro (usado para mensagens)
     * 
     * @return string - Nome do filtro
     */
    public function getNomeFiltro(): string;
}
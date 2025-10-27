<?php
namespace BrasilPag\Repositories;

use BrasilPag\Config\DatabaseConnection;
use PDO;

/**
 * PADRÃO REPOSITORY - Repositório de Preferências
 * 
 * Gerencia a persistência das preferências dos clientes
 */
class PreferenciasRepository {
    
    private PDO $pdo;
    
    public function __construct() {
        $this->pdo = DatabaseConnection::getInstance();
    }
    
    /**
     * Salva as preferências de um cliente
     * 
     * @param array $dados
     * @return int - ID da preferência salva
     */
    public function salvar(array $dados): int {
        $sql = "
            INSERT INTO preferencias_cliente (
                id_cliente, 
                filtro_menu_principal, 
                preferencia_estado, 
                duracao_dias, 
                tipo_viagem, 
                orcamento_estimado, 
                acompanhantes
            ) VALUES (
                :id_cliente, 
                :filtro_menu_principal, 
                :preferencia_estado, 
                :duracao_dias, 
                :tipo_viagem, 
                :orcamento_estimado, 
                :acompanhantes
            )
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute([
            'id_cliente' => $dados['id_cliente'],
            'filtro_menu_principal' => $dados['filtro_menu_principal'],
            'preferencia_estado' => $dados['preferencia_estado'],
            'duracao_dias' => $dados['duracao_dias'] ?? null,
            'tipo_viagem' => $dados['tipo_viagem'] ?? null,
            'orcamento_estimado' => $dados['orcamento_estimado'] ?? null,
            'acompanhantes' => $dados['acompanhantes'] ?? null
        ]);
        
        return (int)$this->pdo->lastInsertId();
    }
    
    /**
     * Busca preferências por ID do cliente
     * 
     * @param int $idCliente
     * @return array
     */
    public function buscarPorCliente(int $idCliente): array {
        $sql = "
            SELECT 
                p.*,
                e.nome as estado_nome,
                e.uf as estado_uf
            FROM preferencias_cliente p
            INNER JOIN estados e ON p.preferencia_estado = e.id
            WHERE p.id_cliente = :id_cliente
            ORDER BY p.id DESC
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute(['id_cliente' => $idCliente]);
        
        return $stmt->fetchAll();
    }
    
    /**
     * Busca uma preferência específica por ID
     * 
     * @param int $id
     * @return array|null
     */
    public function buscarPorId(int $id): ?array {
        $sql = "
            SELECT 
                p.*,
                e.nome as estado_nome,
                e.uf as estado_uf
            FROM preferencias_cliente p
            INNER JOIN estados e ON p.preferencia_estado = e.id
            WHERE p.id = :id
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute(['id' => $id]);
        $result = $stmt->fetch();
        
        return $result ?: null;
    }
}
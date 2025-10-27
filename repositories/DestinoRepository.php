<?php
namespace BrasilPag\Repositories;

use BrasilPag\Config\DatabaseConnection;
use BrasilPag\Models\Destino;
use PDO;

/**
 * PADRÃO REPOSITORY - Repositório de Destinos
 * 
 * Camada de persistência para a entidade Destino.
 * Isola a lógica de acesso ao banco de dados.
 */
class DestinoRepository {
    
    private PDO $pdo;
    
    public function __construct() {
        $this->pdo = DatabaseConnection::getInstance();
    }
    
    /**
     * Busca todos os destinos de um estado específico
     * 
     * @param int $idEstado
     * @return array Array de objetos Destino
     */
    public function buscarPorEstado(int $idEstado): array {
        $sql = "
            SELECT 
                d.id, d.nome, d.descricao, d.preco_diaria, 
                d.filtro_recomendacao,
                c.nome as cidade_nome,
                e.nome as estado_nome
            FROM destinos d
            INNER JOIN cidades c ON d.id_cidade = c.id
            INNER JOIN estados e ON c.id_estado = e.id
            WHERE e.id = :id_estado
            ORDER BY d.preco_diaria ASC
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute(['id_estado' => $idEstado]);
        
        return $this->mapearResultados($stmt->fetchAll());
    }
    
    /**
     * Busca destinos por estado E filtro de recomendação
     * 
     * @param int $idEstado
     * @param string $filtro - Nome do filtro (ex: "Aguas e Calmaria")
     * @return array
     */
    public function buscarPorEstadoEFiltro(int $idEstado, string $filtro): array {
        $sql = "
            SELECT 
                d.id, d.nome, d.descricao, d.preco_diaria, 
                d.filtro_recomendacao,
                c.nome as cidade_nome,
                e.nome as estado_nome
            FROM destinos d
            INNER JOIN cidades c ON d.id_cidade = c.id
            INNER JOIN estados e ON c.id_estado = e.id
            WHERE e.id = :id_estado 
              AND d.filtro_recomendacao = :filtro
            ORDER BY d.preco_diaria ASC
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute([
            'id_estado' => $idEstado,
            'filtro' => $filtro
        ]);
        
        return $this->mapearResultados($stmt->fetchAll());
    }
    
    /**
     * Busca destinos apenas por filtro (todos os estados)
     * 
     * @param string $filtro
     * @return array
     */
    public function buscarPorFiltro(string $filtro): array {
        $sql = "
            SELECT 
                d.id, d.nome, d.descricao, d.preco_diaria, 
                d.filtro_recomendacao,
                c.nome as cidade_nome,
                e.nome as estado_nome
            FROM destinos d
            INNER JOIN cidades c ON d.id_cidade = c.id
            INNER JOIN estados e ON c.id_estado = e.id
            WHERE d.filtro_recomendacao = :filtro
            ORDER BY d.preco_diaria ASC
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute(['filtro' => $filtro]);
        
        return $this->mapearResultados($stmt->fetchAll());
    }
    
    /**
     * Busca um destino por ID
     * 
     * @param int $id
     * @return Destino|null
     */
    public function buscarPorId(int $id): ?Destino {
        $sql = "
            SELECT 
                d.id, d.nome, d.descricao, d.preco_diaria, 
                d.filtro_recomendacao,
                c.nome as cidade_nome,
                e.nome as estado_nome
            FROM destinos d
            INNER JOIN cidades c ON d.id_cidade = c.id
            INNER JOIN estados e ON c.id_estado = e.id
            WHERE d.id = :id
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute(['id' => $id]);
        $row = $stmt->fetch();
        
        return $row ? $this->mapearParaObjeto($row) : null;
    }
    
    /**
     * Busca destinos com tags específicas
     * 
     * @param array $tags - Array de nomes de tags
     * @param int|null $idEstado - Opcional: filtrar por estado
     * @return array
     */
    public function buscarPorTags(array $tags, ?int $idEstado = null): array {
        $placeholders = implode(',', array_fill(0, count($tags), '?'));
        
        $sql = "
            SELECT DISTINCT
                d.id, d.nome, d.descricao, d.preco_diaria, 
                d.filtro_recomendacao,
                c.nome as cidade_nome,
                e.nome as estado_nome
            FROM destinos d
            INNER JOIN cidades c ON d.id_cidade = c.id
            INNER JOIN estados e ON c.id_estado = e.id
            INNER JOIN destino_tags dt ON d.id = dt.id_destino
            INNER JOIN tags t ON dt.id_tag = t.id
            WHERE t.nome IN ($placeholders)
        ";
        
        $params = $tags;
        
        if ($idEstado !== null) {
            $sql .= " AND e.id = ?";
            $params[] = $idEstado;
        }
        
        $sql .= " ORDER BY d.preco_diaria ASC";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute($params);
        
        return $this->mapearResultados($stmt->fetchAll());
    }
    
    /**
     * Mapeia resultados do banco para objetos Destino
     * 
     * @param array $rows
     * @return array
     */
    private function mapearResultados(array $rows): array {
        return array_map([$this, 'mapearParaObjeto'], $rows);
    }
    
    /**
     * Mapeia uma linha do banco para um objeto Destino
     * 
     * @param array $row
     * @return Destino
     */
    private function mapearParaObjeto(array $row): Destino {
        return new Destino(
            (int)$row['id'],
            $row['nome'],
            $row['descricao'],
            (float)$row['preco_diaria'],
            $row['filtro_recomendacao'],
            $row['cidade_nome'] ?? null,
            $row['estado_nome'] ?? null
        );
    }
}
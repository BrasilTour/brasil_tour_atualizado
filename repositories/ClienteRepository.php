<?php
namespace BrasilPag\Repositories;

use BrasilPag\Config\DatabaseConnection;
use PDO;

/**
 * PADRÃO REPOSITORY - Repositório de Clientes
 * 
 * Gerencia a persistência de dados de clientes
 */
class ClienteRepository {
    
    private PDO $pdo;
    
    public function __construct() {
        $this->pdo = DatabaseConnection::getInstance();
    }
    
    /**
     * Busca ou cria um cliente baseado no email
     * 
     * @param string $nome
     * @param string $email
     * @param string|null $telefone
     * @return int - ID do cliente
     */
    public function getOrCreate(string $nome, string $email, ?string $telefone = null): int {
        // Primeiro tenta buscar
        $cliente = $this->buscarPorEmail($email);
        
        if ($cliente) {
            return (int)$cliente['id'];
        }
        
        // Se não existe, cria
        return $this->criar($nome, $email, $telefone);
    }
    
    /**
     * Busca cliente por email
     * 
     * @param string $email
     * @return array|null
     */
    public function buscarPorEmail(string $email): ?array {
        $sql = "SELECT id, nome, email, telefone FROM clientes WHERE email = :email";
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute(['email' => $email]);
        $result = $stmt->fetch();
        
        return $result ?: null;
    }
    
    /**
     * Cria um novo cliente
     * 
     * @param string $nome
     * @param string $email
     * @param string|null $telefone
     * @return int - ID do cliente criado
     */
    public function criar(string $nome, string $email, ?string $telefone = null): int {
        $sql = "
            INSERT INTO clientes (nome, email, telefone) 
            VALUES (:nome, :email, :telefone)
        ";
        
        $stmt = $this->pdo->prepare($sql);
        $stmt->execute([
            'nome' => $nome,
            'email' => $email,
            'telefone' => $telefone
        ]);
        
        return (int)$this->pdo->lastInsertId();
    }
    
    /**
     * Atualiza dados do cliente
     * 
     * @param int $id
     * @param array $dados
     * @return bool
     */
    public function atualizar(int $id, array $dados): bool {
        $campos = [];
        $valores = ['id' => $id];
        
        foreach ($dados as $campo => $valor) {
            if (in_array($campo, ['nome', 'email', 'telefone'])) {
                $campos[] = "$campo = :$campo";
                $valores[$campo] = $valor;
            }
        }
        
        if (empty($campos)) {
            return false;
        }
        
        $sql = "UPDATE clientes SET " . implode(', ', $campos) . " WHERE id = :id";
        $stmt = $this->pdo->prepare($sql);
        
        return $stmt->execute($valores);
    }
}
<?php
namespace BrasilPag\Patterns\Observer;

/**
 * PADRÃO OBSERVER - Interface Observer
 * 
 * Define o contrato para objetos que devem ser notificados
 * quando eventos importantes acontecem no sistema.
 */
interface Observer {
    
    /**
     * Método chamado quando um evento ocorre
     * 
     * @param string $eventName - Nome do evento
     * @param mixed $data - Dados relacionados ao evento
     */
    public function update(string $eventName, $data): void;
}
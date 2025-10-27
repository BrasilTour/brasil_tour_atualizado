<?php
namespace BrasilPag\Patterns\Observer;

/**
 * PADRÃO OBSERVER - Event Manager (Subject)
 * 
 */
class EventManager {
    
    /** @var array Array de observers por evento */
    private array $observers = [];
    
    /**
     * Registra um observer para um evento específico
     * 
     * @param string $eventName - Nome do evento
     * @param Observer|callable $observer - Observer ou função callback
     */
    public function attach(string $eventName, $observer): void {
        if (!isset($this->observers[$eventName])) {
            $this->observers[$eventName] = [];
        }
        
        $this->observers[$eventName][] = $observer;
    }
    
    /**
     * Remove um observer de um evento
     * 
     * @param string $eventName - Nome do evento
     * @param Observer|callable $observer - Observer a ser removido
     */
    public function detach(string $eventName, $observer): void {
        if (!isset($this->observers[$eventName])) {
            return;
        }
        
        $key = array_search($observer, $this->observers[$eventName], true);
        if ($key !== false) {
            unset($this->observers[$eventName][$key]);
        }
    }
    
    /**
     * Notifica todos os observers de um evento específico
     * 
     * @param string $eventName - Nome do evento
     * @param mixed $data - Dados do evento
     */
    public function notify(string $eventName, $data = null): void {
        if (!isset($this->observers[$eventName])) {
            return;
        }
        
        foreach ($this->observers[$eventName] as $observer) {
            if ($observer instanceof Observer) {
                $observer->update($eventName, $data);
            } elseif (is_callable($observer)) {
                // Permite usar funções anônimas como observers
                call_user_func($observer, $data);
            }
        }
    }
    
    /**
     * Retorna todos os observers de um evento
     * 
     * @param string $eventName
     * @return array
     */
    public function getObservers(string $eventName): array {
        return $this->observers[$eventName] ?? [];
    }
}
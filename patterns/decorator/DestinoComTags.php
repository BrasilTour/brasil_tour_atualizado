<?php
namespace BrasilPag\Patterns\Decorator;

/**
 * PADRÃO DECORATOR - Adiciona Tags ao Destino
 * 
 * Decorator concreto que adiciona informações de tags
 * (palavras-chave) ao destino.
 */
class DestinoComTags extends DestinoDecorator {
    
    private array $tags;
    
    public function __construct(DestinoComponent $destino, array $tags = []) {
        parent::__construct($destino);
        $this->tags = $tags;
    }
    
    /**
     * Adiciona informação sobre as tags na descrição extra
     */
    public function getDescricaoExtra(): string {
        $extra = parent::getDescricaoExtra();
        
        if (!empty($this->tags)) {
            $tagsFormatadas = implode(', ', array_map(function($tag) {
                return "#{$tag}";
            }, $this->tags));
            
            $extra .= " | Tags: {$tagsFormatadas}";
        }
        
        return $extra;
    }
    
    /**
     * Retorna as tags do destino
     */
    public function getTags(): array {
        return $this->tags;
    }
    
    /**
     * Verifica se o destino possui uma tag específica
     */
    public function temTag(string $tag): bool {
        return in_array($tag, $this->tags, true);
    }
}
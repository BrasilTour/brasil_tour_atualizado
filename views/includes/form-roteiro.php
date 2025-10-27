<?php
/**
 * VIEW REUTILIZÁVEL - Formulário de Roteiro
 * 
 * Este formulário é usado em todas as 4 páginas de filtro.
 * Para usar, defina as variáveis antes de incluir:
 * 
 * $filtro_titulo = "Águas e Calmaria";
 * $filtro_valor = "Aguas e Calmaria";
 * $filtro_descricao = "Encontre paz e aventura...";
 * $placeholder_destino = "Ex: Locais com água & mar";
 * 
 * Depois inclua: require 'includes/form-roteiro.php';
 */

// Valores padrão caso não sejam definidos
$filtro_titulo = $filtro_titulo ?? "Roteiro";
$filtro_valor = $filtro_valor ?? "Roteiro Personalizado";
$filtro_descricao = $filtro_descricao ?? "";
$placeholder_destino = $placeholder_destino ?? "Ex: Tipo de lugar desejado";
?>

<style>
    .card-tailwind {
        box-shadow: 0 10px 20px rgba(0, 0, 0, 0.5);
        border: 1px solid #e5e7eb;
    }
    .input-style {
        padding: 0.75rem 1rem;
        border: 1px solid #d1d5db;
        border-radius: 0.375rem;
        width: 100%;
        transition: border-color 0.15s ease-in-out;
    }
    .input-style:focus {
        border-color: #1e40af;
        box-shadow: 0 0 0 1px #1e40af;
        outline: none;
    }
    .gradient-button {
        background-image: linear-gradient(to right, #1e40af, #10b981);
        transition: opacity 0.2s ease-in-out;
    }
    .gradient-button:hover { opacity: 0.9; }
    .loading-overlay {
        display: none;
        position: fixed;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background: rgba(0, 0, 0, 0.7);
        z-index: 9999;
        align-items: center;
        justify-content: center;
    }
    .loading-overlay.active { display: flex; }
    .spinner {
        border: 4px solid #f3f3f3;
        border-top: 4px solid #1e40af;
        border-radius: 50%;
        width: 50px;
        height: 50px;
        animation: spin 1s linear infinite;
    }
    @keyframes spin {
        0% { transform: rotate(0deg); }
        100% { transform: rotate(360deg); }
    }
</style>

<div class="card-tailwind w-full bg-white rounded-xl p-6 md:p-8">
    
    <header class="flex items-center text-blue-900 mb-6">
        <svg class="w-8 h-8 mr-3" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
            <path stroke-linecap="round" stroke-linejoin="round" d="M9 20l-5.447-2.724A1 1 0 013 16.382V5.618a1 1 0 011.447-.894L9 7m0 13l6-3m-6 3V7m6 10l4.553 2.276A1 1 0 0021 18.382V7.618a1 1 0 00-.553-.894L15 4m0 13V4m0 0L9 7" />
        </svg>
        <h2 class="text-xl md:text-2xl font-bold">Monte seu Roteiro Mágico</h2>
    </header>

    <form method="POST" action="/?route=preferencias/salvar" id="itinerary-form" class="space-y-6">
        
        <!-- Campo oculto com o filtro -->
        <input type="hidden" name="filtro_menu_principal" value="<?php echo htmlspecialchars($filtro_valor); ?>">
        
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label for="estado" class="block text-sm font-medium text-gray-700 mb-1">
                    Qual estado você quer ir? *
                </label>
                <input 
                    type="text" 
                    id="estado" 
                    name="estado"
                    placeholder="Ex: Piauí, PI ou Minas Gerais" 
                    required 
                    class="input-style">
                <small class="text-gray-500 text-xs">Digite o nome completo ou a sigla (UF)</small>
            </div>
            
            <div>
                <label for="destination" class="block text-sm font-medium text-gray-700 mb-1">
                    Destino ou tipo de lugar
                </label>
                <input 
                    type="text" 
                    id="destination" 
                    name="tipo_viagem"
                    placeholder="<?php echo htmlspecialchars($placeholder_destino); ?>" 
                    class="input-style">
            </div>
        </div>

        <div class="grid grid-cols-3 gap-4">
            <div>
                <label for="duracao_dias" class="block text-sm font-medium text-gray-700 mb-1">
                    Duração (dias) *
                </label>
                <input 
                    type="number" 
                    id="duracao_dias" 
                    name="duracao_dias"
                    value="5" 
                    min="1" 
                    max="30"
                    required 
                    class="input-style">
            </div>
            
            <div>
                <label for="orcamento" class="block text-sm font-medium text-gray-700 mb-1">
                    Orçamento *
                </label>
                <select id="orcamento" name="orcamento" required class="input-style bg-white appearance-none">
                    <option value="moderado" selected>Moderado</option>
                    <option value="economico">Econômico</option>
                    <option value="premium">Premium</option>
                </select>
            </div>
            
            <div>
                <label for="acompanhantes" class="block text-sm font-medium text-gray-700 mb-1">
                    Nº de viajantes *
                </label>
                <input 
                    type="number" 
                    id="acompanhantes" 
                    name="acompanhantes"
                    value="2" 
                    min="1" 
                    max="20"
                    required 
                    class="input-style">
            </div>
        </div>

        <div>
            <label for="preferences" class="block text-sm font-medium text-gray-700 mb-1">
                Preferências ou pedidos especiais
            </label>
            <textarea 
                id="preferences" 
                name="preferences"
                rows="3" 
                placeholder="Ex: Gostaria de opções vegetarianas, prefiro lugares com pouca gente, gosto de trilhas, etc." 
                class="input-style resize-none"></textarea>
            <small class="text-gray-500 text-xs">
                💡 Seja específico! Isso nos ajuda a encontrar os melhores destinos para você.
            </small>
        </div>

        <button 
            type="submit" 
            id="generate-button" 
            class="gradient-button text-white font-semibold py-3 rounded-md w-full flex items-center justify-center space-x-2 shadow-lg">
            <svg class="w-5 h-5" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
                <path stroke-linecap="round" stroke-linejoin="round" d="M5 3v4M3 5h4M6 17v4m-2-2h4m5-16l2.286 6.857L21 12l-5.714 2.143L13 21l-2.286-6.857L5 12l5.714-2.143L13 3z" />
            </svg>
            <span id="button-text">Gerar Roteiro Personalizado</span>
        </button>
        
        <p class="text-xs text-gray-500 text-center">
            * Campos obrigatórios
        </p>
    </form>
</div>

<!-- Loading Overlay -->
<div id="loading-overlay" class="loading-overlay">
    <div class="text-center text-white">
        <div class="spinner mx-auto mb-4"></div>
        <p class="text-lg font-semibold">Montando seu roteiro mágico...</p>
        <p class="text-sm mt-2">Aguarde enquanto buscamos os melhores destinos</p>
    </div>
</div>

<script>
// Mostra loading ao submeter o formulário
document.getElementById('itinerary-form').addEventListener('submit', function() {
    document.getElementById('loading-overlay').classList.add('active');
});
</script>
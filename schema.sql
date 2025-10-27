
CREATE DATABASE IF NOT EXISTS brasil_pag_db;
USE brasil_pag_db;
-- 1. TABELA ESTADOS
-- Tabela de referência para armazenar os estados brasileiros (melhor normalização)
CREATE TABLE IF NOT EXISTS estados (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    uf CHAR(2) NOT NULL UNIQUE
);
-- 2. TABELA CIDADES
-- Tabela de referência para as cidades, relacionada ao estado
CREATE TABLE IF NOT EXISTS cidades (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    id_estado INT NOT NULL,
    -- Adicionando um índice para buscas por estado
    INDEX idx_cidade_estado (id_estado),
    FOREIGN KEY (id_estado) REFERENCES estados(id)
);
-- 3. TABELA USUARIOS
-- Gerenciamento de acessos (admin, etc.)
CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(50) NOT NULL UNIQUE,
    -- A senha deve ser armazenada como HASH (e.g., SHA-256), nunca em texto puro!
    senha_hash VARCHAR(255) NOT NULL,
    tipo_perfil ENUM('admin', 'editor', 'usuario_comum') NOT NULL DEFAULT 'usuario_comum'
);
-- Insere um usuário admin para testes (Lembre-se de hashear 'admin123' na aplicação real)
-- Nota: 'admin123_hash_aqui' deve ser substituído pelo hash real da senha 'admin123'
INSERT INTO usuarios (usuario, senha_hash, tipo_perfil)
VALUES ('admin', 'admin123_hash_aqui', 'admin');
-- 4. TABELA DESTINOS (AJUSTADA)
-- Os pontos turísticos/pacotes que serão exibidos e gerenciados
CREATE TABLE IF NOT EXISTS destinos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao TEXT,
    preco_diaria DECIMAL(10, 2) NOT NULL,
    -- ALTERAÇÃO: Usa ENUM para padronizar com os 4 menus e garantir a integridade do filtro.
    filtro_recomendacao ENUM('Passeios e Lazer', 'Aguas e Calmaria', 'Turismo Historico', 'Roteiro Personalizado') NOT NULL,
    id_cidade INT NOT NULL,
    -- Relacionamento com Cidades
    INDEX idx_destino_cidade (id_cidade),
    FOREIGN KEY (id_cidade) REFERENCES cidades(id)
);
-- 5. TABELA TAGS (NOVA - Opcional, mas Altamente Recomendada para o "Roteiro Personalizado")
-- Armazena palavras-chave (ex: 'Gastronomia', 'Comercio', 'Praia', 'Cachoeira')
CREATE TABLE IF NOT EXISTS tags (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE
);
-- 6. TABELA DESTINO_TAGS (NOVA - Tabela N:M)
-- Relaciona Destinos a várias Tags
CREATE TABLE IF NOT EXISTS destino_tags (
    id_destino INT NOT NULL,
    id_tag INT NOT NULL,
    
    PRIMARY KEY (id_destino, id_tag),
    FOREIGN KEY (id_destino) REFERENCES destinos(id),
    FOREIGN KEY (id_tag) REFERENCES tags(id)
);
-- 7. TABELA CLIENTES (ou Preferencias/Contatos)
-- Tabela para armazenar as informações do formulário de contato/preferências do usuário anônimo
CREATE TABLE IF NOT EXISTS clientes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    -- Não guardamos a senha ou login aqui, pois é para o formulário de contato/preferência
);
-- 8. TABELA PREFERENCIAS_CLIENTE (AJUSTADA)
-- Armazena as 5 respostas do formulário + a escolha do menu que guiam a recomendação (O Roteiro Mágico)
CREATE TABLE IF NOT EXISTS preferencias_cliente (
    id INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    -- ALTERAÇÃO 1: Guarda a escolha do Menu Principal (Passo 1 do fluxo)
    filtro_menu_principal ENUM('Passeios e Lazer', 'Aguas e Calmaria', 'Turismo Historico', 'Roteiro Personalizado') NOT NULL,
    
    -- ALTERAÇÃO 2: Guarda o ID do Estado escolhido no formulário para melhor relacionamento
    preferencia_estado INT NOT NULL, -- O formulário deve coletar o estado desejado
    
    duracao_dias INT,
    tipo_viagem VARCHAR(50), -- Ex: 'Aventura', 'Cultural', 'Relaxamento' (Melhor se fosse um ENUM também)
    orcamento_estimado DECIMAL(10, 2),
    acompanhantes INT,
    
    FOREIGN KEY (id_cliente) REFERENCES clientes(id),
    FOREIGN KEY (preferencia_estado) REFERENCES estados(id)
);
-- 9. TABELA ROTEIROS
-- Os roteiros finais sugeridos, que podem ser gerados com base nas preferências
CREATE TABLE IF NOT EXISTS roteiros (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome_roteiro VARCHAR(100) NOT NULL,
    descricao TEXT NOT NULL,
    -- O roteiro é resultado de uma preferência específica
    id_preferencia_cliente INT NOT NULL,
    
    FOREIGN KEY (id_preferencia_cliente) REFERENCES preferencias_cliente(id)
);
-- 10. TABELA ROTEIRO_DESTINOS (Tabela N:M)
-- Relaciona o roteiro final com os destinos que o compõem (a lista do modal)
CREATE TABLE IF NOT EXISTS roteiro_destinos (
    id_roteiro INT NOT NULL,
    id_destino INT NOT NULL,
    ordem INT, -- Ordem que o destino deve aparecer no roteiro
    
    PRIMARY KEY (id_roteiro, id_destino),
    FOREIGN KEY (id_roteiro) REFERENCES roteiros(id),
    FOREIGN KEY (id_destino) REFERENCES destinos(id)
);

-- ########################### ESTADO: PIAUÍ (PI) ##########################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
-- Garante a inserção do estado 'Piauí' (PI). Usa ON DUPLICATE KEY UPDATE
-- para evitar erro se o estado já existir (assumindo 'uf' ou 'nome' é UNIQUE).
INSERT INTO estados (nome, uf) VALUES ('Piauí', 'PI')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável (necessário para as próximas inserções)
SET @id_pi = (SELECT id FROM estados WHERE uf = 'PI');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_pi).
INSERT INTO cidades (nome, id_estado) VALUES
('Teresina', @id_pi),
('Parnaíba', @id_pi),
('Picos', @id_pi),
('São Raimundo Nonato', @id_pi),
('Luís Correia', @id_pi),
('Floriano', @id_pi),
('Cajueiro da Praia', @id_pi)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_teresina = (SELECT id FROM cidades WHERE nome = 'Teresina');
SET @id_parnaiba = (SELECT id FROM cidades WHERE nome = 'Parnaíba');
SET @id_picos = (SELECT id FROM cidades WHERE nome = 'Picos');
SET @id_sao_raimundo = (SELECT id FROM cidades WHERE nome = 'São Raimundo Nonato');
SET @id_luis_correia = (SELECT id FROM cidades WHERE nome = 'Luís Correia');
SET @id_floriano = (SELECT id FROM cidades WHERE nome = 'Floriano');
SET @id_cajueiro = (SELECT id FROM cidades WHERE nome = 'Cajueiro da Praia');


-- 3. INSERÇÃO DE TAGS
-- As tags são baseadas nos arquivos de dados e são inseridas apenas uma vez.
-- Usa ON DUPLICATE KEY UPDATE para evitar erro se a tag já existir (necessário que 'nome' seja UNIQUE).
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Festivais de Teatro e Música'),
('Ecoturismo de Delta/Mangue'),
('Aventura Extrema (Rapel/Escalada)'),
('Arqueologia e História Antiga (Sítios)'),
('Aventura Aquática (Kitesurf)'),
('Infraestrutura para Crianças'),
('Arquitetura Antiga e Histórica'),
('Experiências Gastronômicas'),
('Artesanato Famoso (Cerâmica Arqueológica)')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_festivais_teatro = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_ecoturismo_delta = (SELECT id FROM tags WHERE nome = 'Ecoturismo de Delta/Mangue');
SET @tag_aventura_extrema = (SELECT id FROM tags WHERE nome = 'Aventura Extrema (Rapel/Escalada)');
SET @tag_arqueologia = (SELECT id FROM tags WHERE nome = 'Arqueologia e História Antiga (Sítios)');
SET @tag_kitesurf = (SELECT id FROM tags WHERE nome = 'Aventura Aquática (Kitesurf)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_artesanato_arqueologico = (SELECT id FROM tags WHERE nome = 'Artesanato Famoso (Cerâmica Arqueológica)');


-- 4. INSERÇÃO DE DESTINOS
-- É necessário rodar esta parte apenas UMA vez para evitar duplicidade.
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer
('Teresina: Lazer Urbano Completo e Gastronomia', 'Capital com shoppings, vida noturna, gastronomia variada (incluindo culinária de cajuína/carnes) e eventos de grande porte. Destaque para o Encontro dos Rios.', 180.00, 'Passeios e Lazer', @id_teresina),
('Parnaíba: Lazer Urbano, Modernidade e Cultura', 'A segunda maior cidade. Concentra lazer urbano, shoppings, bares temáticos, eventos culturais regionais e gastronomia diversificada.', 150.00, 'Passeios e Lazer', @id_parnaiba),
('Picos: Comércio, Lazer Urbano e Vida Noturna', 'Polo de comércio e serviços do centro-sul do PI. Oferece lazer urbano com shopping, cinema e vida noturna ativa.', 120.00, 'Passeios e Lazer', @id_picos),
('Floriano: Festivais de Teatro e Cultura', 'Focada em eventos culturais e artísticos, como o Festival Nacional de Teatro. Possui museus e espaços interativos.', 100.00, 'Passeios e Lazer', @id_floriano),

-- Águas e Calmaria
('Delta do Parnaíba (Cajueiro da Praia): Ecoturismo de Delta', 'Passeios de barco no único delta em mar aberto das Américas. Foco em praias selvagens, dunas e observação de fauna (garças e guarás).', 220.00, 'Aguas e Calmaria', @id_cajueiro),

-- Aventura e Adrenalina
('Serra da Capivara: Arqueologia e Escalada', 'Patrimônio Mundial da UNESCO. Sítio arqueológico com a maior concentração de arte rupestre das Américas. Oferece trilhas e a experiência de escalada e rapel (pedal de arame) no entorno.', 150.00, 'Aventura e Adrenalina', @id_sao_raimundo),
('Luís Correia: Praias e Aventura de Kitesurf', 'Praias como Barra Grande e Praia do Coqueiro, mundialmente famosas para a prática de Kitesurf. Possui infraestrutura familiar (piscinas naturais).', 250.00, 'Aventura e Adrenalina', @id_luis_correia),
('Pedro II: Aventura em Cachoeiras e Natureza', 'Cidade serrana famosa pelo opala. Oferece cachoeiras (Cachoeira do Salto Liso), trilhas e mirantes para quem busca ecoturismo e aventura moderada.', 120.00, 'Aventura e Adrenalina', @id_parnaiba), -- Usando Parnaíba como base ou polo de referência

-- Turismo Histórico
('Parnaíba: Arquitetura e História Antiga (Porto das Barcas)', 'Centro histórico e arquitetônico, com destaque para o Porto das Barcas, um complexo de lazer com arquitetura antiga, que sedia o MIB (Museu Interativo do Delta do Parnaíba).', 150.00, 'Turismo Historico', @id_parnaiba),

-- Roteiro Personalizado
('Delta do Parnaíba (Luís Correia/Cajueiro): Aventura de Kitesurf e Ecoturismo', 'Foco em: Aventura Aquática (Kitesurf), Ecoturismo de Delta/Mangue e Praias.', 250.00, 'Roteiro Personalizado', @id_luis_correia),
('São Raimundo Nonato: História, Arqueologia e Aventuras Radicais', 'Foco em: Arqueologia e História Antiga, Aventura Extrema (Rapel/Escalada) e Lugares Únicos (Formações rochosas).', 150.00, 'Roteiro Personalizado', @id_sao_raimundo);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_teresina_lazer = (SELECT id FROM destinos WHERE nome = 'Teresina: Lazer Urbano Completo e Gastronomia');
SET @dest_parnaiba_lazer = (SELECT id FROM destinos WHERE nome = 'Parnaíba: Lazer Urbano, Modernidade e Cultura');
SET @dest_picos = (SELECT id FROM destinos WHERE nome = 'Picos: Comércio, Lazer Urbano e Vida Noturna');
SET @dest_floriano = (SELECT id FROM destinos WHERE nome = 'Floriano: Festivais de Teatro e Cultura');
SET @dest_delta_ecoturismo = (SELECT id FROM destinos WHERE nome = 'Delta do Parnaíba (Cajueiro da Praia): Ecoturismo de Delta');
SET @dest_serra_capivara = (SELECT id FROM destinos WHERE nome = 'Serra da Capivara: Arqueologia e Escalada');
SET @dest_luis_correia = (SELECT id FROM destinos WHERE nome = 'Luís Correia: Praias e Aventura de Kitesurf');
SET @dest_pedro_ii = (SELECT id FROM destinos WHERE nome = 'Pedro II: Aventura em Cachoeiras e Natureza');
SET @dest_parnaiba_historia = (SELECT id FROM destinos WHERE nome = 'Parnaíba: Arquitetura e História Antiga (Porto das Barcas)');
SET @dest_delta_personalizado = (SELECT id FROM destinos WHERE nome = 'Delta do Parnaíba (Luís Correia/Cajueiro): Aventura de Kitesurf e Ecoturismo');
SET @dest_sao_raimundo_personalizado = (SELECT id FROM destinos WHERE nome = 'São Raimundo Nonato: História, Arqueologia e Aventuras Radicais');

INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Teresina
(@dest_teresina_lazer, @tag_lazer_urbano),
(@dest_teresina_lazer, @tag_gastronomia),

-- Parnaíba (Lazer)
(@dest_parnaiba_lazer, @tag_lazer_urbano),
(@dest_parnaiba_lazer, @tag_gastronomia),

-- Picos
(@dest_picos, @tag_lazer_urbano),

-- Floriano
(@dest_floriano, @tag_festivais_teatro),
(@dest_floriano, @tag_arquitetura_antiga),

-- Delta do Parnaíba (Ecoturismo)
(@dest_delta_ecoturismo, @tag_ecoturismo_delta),
(@dest_delta_ecoturismo, @tag_criancas),
(@dest_delta_ecoturismo, @tag_gastronomia),

-- Serra da Capivara
(@dest_serra_capivara, @tag_arqueologia),
(@dest_serra_capivara, @tag_aventura_extrema),
(@dest_serra_capivara, @tag_artesanato_arqueologico),

-- Luís Correia
(@dest_luis_correia, @tag_kitesurf),
(@dest_luis_correia, @tag_criancas),

-- Pedro II
(@dest_pedro_ii, @tag_aventura_extrema),

-- Parnaíba (História)
(@dest_parnaiba_historia, @tag_arquitetura_antiga),

-- Roteiro Personalizado (Delta)
(@dest_delta_personalizado, @tag_kitesurf),
(@dest_delta_personalizado, @tag_ecoturismo_delta),

-- Roteiro Personalizado (São Raimundo)
(@dest_sao_raimundo_personalizado, @tag_arqueologia),
(@dest_sao_raimundo_personalizado, @tag_aventura_extrema)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM PIAUÍ #################################
-- #######################################################################

-- #######################################################################
-- ########################### ESTADO: RONDÔNIA (RO) #######################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
-- Garante a inserção do estado 'Rondônia' (RO).
INSERT INTO estados (nome, uf) VALUES ('Rondônia', 'RO')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_ro = (SELECT id FROM estados WHERE uf = 'RO');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_ro).
INSERT INTO cidades (nome, id_estado) VALUES
('Porto Velho', @id_ro),
('Ji-Paraná', @id_ro),
('Ariquemes', @id_ro),
('Vilhena', @id_ro),
('Guajará-Mirim', @id_ro),
('Nova União', @id_ro),
('Rolim de Moura', @id_ro),
('Cacoal', @id_ro)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_portovelho = (SELECT id FROM cidades WHERE nome = 'Porto Velho');
SET @id_jiparana = (SELECT id FROM cidades WHERE nome = 'Ji-Paraná');
SET @id_ariquemes = (SELECT id FROM cidades WHERE nome = 'Ariquemes');
SET @id_vilhena = (SELECT id FROM cidades WHERE nome = 'Vilhena');
SET @id_guajara_mirim = (SELECT id FROM cidades WHERE nome = 'Guajará-Mirim');
SET @id_nova_uniao = (SELECT id FROM cidades WHERE nome = 'Nova União');
SET @id_rolim_moura = (SELECT id FROM cidades WHERE nome = 'Rolim de Moura');
SET @id_cacoal = (SELECT id FROM cidades WHERE nome = 'Cacoal');


-- 3. INSERÇÃO DE TAGS
-- As tags são baseadas nos arquivos de dados e são inseridas apenas uma vez.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Infraestrutura para Crianças'),
('Festivais de Teatro e Música'),
('Cultura de Fronteira'),
('Arquitetura Antiga e Histórica'),
('Aventura Extrema (Selva/Parque)'),
('Aventura Aquática (Caiaque/Natação)'),
('Experiências Gastronômicas'),
('Artesanato Famoso (Polo Artesanal)'),
('Aventura Militar/Histórica')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_festivais_teatro = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_fronteira = (SELECT id FROM tags WHERE nome = 'Cultura de Fronteira');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_selva = (SELECT id FROM tags WHERE nome = 'Aventura Extrema (Selva/Parque)');
SET @tag_aventura_aquatica = (SELECT id FROM tags WHERE nome = 'Aventura Aquática (Caiaque/Natação)');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_artesanato = (SELECT id FROM tags WHERE nome = 'Artesanato Famoso (Polo Artesanal)');
SET @tag_aventura_militar = (SELECT id FROM tags WHERE nome = 'Aventura Militar/Histórica');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer
('Porto Velho: Lazer Urbano e Gastronomia Completa', 'Capital com shoppings, pubs, vida noturna, gastronomia variada e parques urbanos. O principal centro de lazer e eventos do estado.', 180.00, 'Passeios e Lazer', @id_portovelho),
('Ji-Paraná: Polo de Negócios e Eventos', 'Cidade polo de eventos (Expoji) e negócios. Oferece lazer urbano com shopping, cinema, bares temáticos e intensa vida noturna regional.', 130.00, 'Passeios e Lazer', @id_jiparana),
('Ariquemes: Comércio, Lazer Urbano e Gastronomia', 'Terceira maior cidade do estado. Possui shopping, lazer urbano moderno, comércio forte e uma gastronomia diversificada.', 110.00, 'Passeios e Lazer', @id_ariquemes),
('Cacoal: Lazer Urbano e Polo Agroindustrial', 'Polo agroindustrial e de serviços com boa infraestrutura de lazer urbano, bares e parques. Conhecida pela qualidade de vida e eventos de agronegócios.', 100.00, 'Passeios e Lazer', @id_cacoal),

-- Aguas e Calmaria
('Nova União / Teixeirópolis: Parques Aquáticos Famosos', 'Abriga o Vale das Cachoeiras, um dos maiores parques aquáticos do Norte do Brasil, ideal para lazer familiar e atividades aquáticas.', 150.00, 'Aguas e Calmaria', @id_nova_uniao),

-- Aventura e Adrenalina
('Guajará-Mirim: Aventura e Cultura Binacional (Fronteira)', 'Cidade de fronteira com a Bolívia, com intensa troca cultural e arquitetura particular. Oferece a aventura da travessia e eventos de rua.', 80.00, 'Aventura e Adrenalina', @id_guajara_mirim),
('Parque Nacional de Pacaás Novos: Aventura em Cachoeiras e Selva', 'Um dos maiores parques de RO, com foco em ecoturismo, trilhas e cachoeiras (como a Cachoeira do Paredão). Base para aventura moderada a extrema.', 120.00, 'Aventura e Adrenalina', @id_portovelho), -- Usando Porto Velho como polo de acesso/base

-- Turismo Histórico
('Porto Velho: História Ferroviária e Militar (Estrada de Ferro e Forte)', 'Destaque para o Museu da Estrada de Ferro Madeira-Mamoré e o Forte Príncipe da Beira, marcos da história de Rondônia e da ocupação militar da Amazônia.', 180.00, 'Turismo Historico', @id_portovelho),
('Guajará-Mirim: Cultura de Fronteira e Arquitetura Antiga', 'Cidade marcada pela história da ferrovia e pela cultura de fronteira. Possui um Museu Ferroviário e arquitetura binacional única.', 80.00, 'Turismo Historico', @id_guajara_mirim),
('Rolim de Moura: Polo Artesanal e Cultura Regional', 'Polo de artesanato reconhecido e centro de eventos e festivais regionais que celebram a cultura local.', 90.00, 'Turismo Historico', @id_rolim_moura);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_portovelho_lazer = (SELECT id FROM destinos WHERE nome = 'Porto Velho: Lazer Urbano e Gastronomia Completa');
SET @dest_jiparana = (SELECT id FROM destinos WHERE nome = 'Ji-Paraná: Polo de Negócios e Eventos');
SET @dest_ariquemes = (SELECT id FROM destinos WHERE nome = 'Ariquemes: Comércio, Lazer Urbano e Gastronomia');
SET @dest_cacoal = (SELECT id FROM destinos WHERE nome = 'Cacoal: Lazer Urbano e Polo Agroindustrial');
SET @dest_parque_aquatico = (SELECT id FROM destinos WHERE nome = 'Nova União / Teixeirópolis: Parques Aquáticos Famosos');
SET @dest_guajara_mirim_aventura = (SELECT id FROM destinos WHERE nome = 'Guajará-Mirim: Aventura e Cultura Binacional (Fronteira)');
SET @dest_pacaas_novos = (SELECT id FROM destinos WHERE nome = 'Parque Nacional de Pacaás Novos: Aventura em Cachoeiras e Selva');
SET @dest_portovelho_historia = (SELECT id FROM destinos WHERE nome = 'Porto Velho: História Ferroviária e Militar (Estrada de Ferro e Forte)');
SET @dest_guajara_mirim_historia = (SELECT id FROM destinos WHERE nome = 'Guajará-Mirim: Cultura de Fronteira e Arquitetura Antiga');
SET @dest_rolim_moura = (SELECT id FROM destinos WHERE nome = 'Rolim de Moura: Polo Artesanal e Cultura Regional');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Porto Velho (Lazer)
(@dest_portovelho_lazer, @tag_lazer_urbano),
(@dest_portovelho_lazer, @tag_gastronomia),

-- Ji-Paraná
(@dest_jiparana, @tag_lazer_urbano),
(@dest_jiparana, @tag_gastronomia),

-- Ariquemes
(@dest_ariquemes, @tag_lazer_urbano),
(@dest_ariquemes, @tag_gastronomia),

-- Cacoal
(@dest_cacoal, @tag_lazer_urbano),

-- Parques Aquáticos (Nova União)
(@dest_parque_aquatico, @tag_criancas),
(@dest_parque_aquatico, @tag_aventura_aquatica),

-- Guajará-Mirim (Aventura/Fronteira)
(@dest_guajara_mirim_aventura, @tag_fronteira),
(@dest_guajara_mirim_aventura, @tag_festivais_teatro),

-- Pacaás Novos
(@dest_pacaas_novos, @tag_aventura_selva),
(@dest_pacaas_novos, @tag_aventura_aquatica),

-- Porto Velho (História)
(@dest_portovelho_historia, @tag_arquitetura_antiga),
(@dest_portovelho_historia, @tag_aventura_militar),

-- Guajará-Mirim (História)
(@dest_guajara_mirim_historia, @tag_arquitetura_antiga),
(@dest_guajara_mirim_historia, @tag_fronteira),

-- Rolim de Moura
(@dest_rolim_moura, @tag_artesanato),
(@dest_rolim_moura, @tag_festivais_teatro)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM RONDÔNIA ##############################
-- #######################################################################
-- #######################################################################
-- ########################### ESTADO: MARANHÃO (MA) #######################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Maranhão', 'MA')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_ma = (SELECT id FROM estados WHERE uf = 'MA');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_ma).
INSERT INTO cidades (nome, id_estado) VALUES
('São Luís', @id_ma),
('Imperatriz', @id_ma),
('Barreirinhas', @id_ma),
('Santo Amaro do Maranhão', @id_ma),
('Carolina', @id_ma),
('Tutóia', @id_ma)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_sao_luis = (SELECT id FROM cidades WHERE nome = 'São Luís');
SET @id_imperatriz = (SELECT id FROM cidades WHERE nome = 'Imperatriz');
SET @id_barreirinhas = (SELECT id FROM cidades WHERE nome = 'Barreirinhas');
SET @id_santo_amaro = (SELECT id FROM cidades WHERE nome = 'Santo Amaro do Maranhão');
SET @id_carolina = (SELECT id FROM cidades WHERE nome = 'Carolina');
SET @id_tutoia = (SELECT id FROM cidades WHERE nome = 'Tutóia');


-- 3. INSERÇÃO DE TAGS
-- As tags são inseridas apenas uma vez.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Arquitetura Antiga e Histórica'),
('Experiências Gastronômicas'),
('Lugares Únicos (Dunas e Natureza)'),
('Aventura Aquática (Caiaque/Kitesurf)'),
('Aventura Extrema (Rapel/Canyons)'),
('Aventura em Natureza (Cachoeiras)'),
('Infraestrutura para Crianças'),
('Festivais de Teatro e Música'),
('Artesanato Famoso')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Dunas e Natureza)');
SET @tag_aventura_aquatica = (SELECT id FROM tags WHERE nome = 'Aventura Aquática (Caiaque/Kitesurf)');
SET @tag_aventura_extrema = (SELECT id FROM tags WHERE nome = 'Aventura Extrema (Rapel/Canyons)');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Cachoeiras)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_artesanato = (SELECT id FROM tags WHERE nome = 'Artesanato Famoso');


-- 4. INSERÇÃO DE DESTINOS
-- É necessário rodar esta parte apenas UMA vez para evitar duplicidade.
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer
('São Luís: Lazer Urbano Completo e Gastronomia', 'Capital com shoppings, vida noturna vibrante, gastronomia contemporânea e eventos de grande porte.', 180.00, 'Passeios e Lazer', @id_sao_luis),
('Imperatriz: Polo Regional de Lazer Urbano e Eventos', 'Segunda maior cidade, com vida noturna intensa, bares, restaurantes e eventos regionais, sendo o centro econômico do sul do estado.', 130.00, 'Passeios e Lazer', @id_imperatriz),
('São Luís: Centro Histórico, Cultura e Arquitetura Antiga', 'Patrimônio Mundial da UNESCO. Famoso pelos casarões coloniais revestidos em azulejos portugueses, museus e lojas de artesanato local.', 180.00, 'Turismo Historico', @id_sao_luis),

-- Águas e Calmaria
('Barreirinhas: Lençóis Maranhenses (Balão e Aventura)', 'Acesso ao principal polo dos Lençóis Maranhenses, com dunas e lagoas. Destaque para passeios de lancha e a experiência de sobrevoo de balão.', 250.00, 'Aguas e Calmaria', @id_barreirinhas),
('Santo Amaro do Maranhão: Lençóis Intactos e Isolados', 'O "Lençóis Original". Abriga as dunas e lagoas mais próximas e menos movimentadas, oferecendo uma experiência de natureza e aventura mais isolada.', 150.00, 'Aguas e Calmaria', @id_santo_amaro),
('Tutóia: Natureza Única, Avistamento de Fauna e Kitesurf', 'Porta de entrada para a Rota das Emoções, famosa por praias, o ecoturismo do Delta do Parnaíba e a prática de kitesurf.', 120.00, 'Aguas e Calmaria', @id_tutoia),

-- Aventura e Adrenalina
('Carolina: Aventura na Chapada das Mesas (Cachoeiras e Canyons)', 'Base para a Chapada das Mesas. Famosa pela Cachoeira de Pedra Caída, cânions, tirolesas, rapel e balneários com piscinas naturais.', 160.00, 'Aventura e Adrenalina', @id_carolina),

-- Roteiro Personalizado
('Lençóis Maranhenses: Roteiro Completo (Santo Amaro e Barreirinhas)', 'Foco em: Lugares Únicos, Aventura Aquática (Caiaque), Aventura Extrema (Trilhas e Dunas) e Fotografia.', 200.00, 'Roteiro Personalizado', @id_barreirinhas);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_sl_lazer = (SELECT id FROM destinos WHERE nome = 'São Luís: Lazer Urbano Completo e Gastronomia');
SET @dest_imperatriz = (SELECT id FROM destinos WHERE nome = 'Imperatriz: Polo Regional de Lazer Urbano e Eventos');
SET @dest_sl_historia = (SELECT id FROM destinos WHERE nome = 'São Luís: Centro Histórico, Cultura e Arquitetura Antiga');
SET @dest_barreirinhas = (SELECT id FROM destinos WHERE nome = 'Barreirinhas: Lençóis Maranhenses (Balão e Aventura)');
SET @dest_santo_amaro = (SELECT id FROM destinos WHERE nome = 'Santo Amaro do Maranhão: Lençóis Intactos e Isolados');
SET @dest_tutoia = (SELECT id FROM destinos WHERE nome = 'Tutóia: Natureza Única, Avistamento de Fauna e Kitesurf');
SET @dest_carolina = (SELECT id FROM destinos WHERE nome = 'Carolina: Aventura na Chapada das Mesas (Cachoeiras e Canyons)');
SET @dest_lencois_completo = (SELECT id FROM destinos WHERE nome = 'Lençóis Maranhenses: Roteiro Completo (Santo Amaro e Barreirinhas)');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- São Luís (Lazer)
(@dest_sl_lazer, @tag_lazer_urbano),
(@dest_sl_lazer, @tag_gastronomia),
(@dest_sl_lazer, @tag_festivais),

-- Imperatriz
(@dest_imperatriz, @tag_lazer_urbano),
(@dest_imperatriz, @tag_gastronomia),

-- São Luís (História)
(@dest_sl_historia, @tag_arquitetura_antiga),
(@dest_sl_historia, @tag_artesanato),

-- Barreirinhas
(@dest_barreirinhas, @tag_lugares_unicos),
(@dest_barreirinhas, @tag_aventura_aquatica),
(@dest_barreirinhas, @tag_criancas),

-- Santo Amaro
(@dest_santo_amaro, @tag_lugares_unicos),
(@dest_santo_amaro, @tag_aventura_aquatica),

-- Tutóia
(@dest_tutoia, @tag_lugares_unicos),
(@dest_tutoia, @tag_aventura_aquatica),

-- Carolina
(@dest_carolina, @tag_aventura_natureza),
(@dest_carolina, @tag_aventura_extrema),
(@dest_carolina, @tag_criancas),

-- Roteiro Lençóis
(@dest_lencois_completo, @tag_lugares_unicos),
(@dest_lencois_completo, @tag_aventura_aquatica),
(@dest_lencois_completo, @tag_aventura_extrema)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM MARANHÃO ##############################
-- #######################################################################

-- #######################################################################
-- ########################### ESTADO: AMAPÁ (AP) ##########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
-- Garante a inserção do estado 'Amapá' (AP).
INSERT INTO estados (nome, uf) VALUES ('Amapá', 'AP')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_ap = (SELECT id FROM estados WHERE uf = 'AP');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_ap).
INSERT INTO cidades (nome, id_estado) VALUES
('Macapá', @id_ap),
('Santana', @id_ap),
('Laranjal do Jari', @id_ap),
('Mazagão', @id_ap),
('Serra do Navio', @id_ap),
('Oiapoque', @id_ap)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_macapa = (SELECT id FROM cidades WHERE nome = 'Macapá');
SET @id_santana = (SELECT id FROM cidades WHERE nome = 'Santana');
SET @id_laranjal = (SELECT id FROM cidades WHERE nome = 'Laranjal do Jari');
SET @id_mazagao = (SELECT id FROM cidades WHERE nome = 'Mazagão');
SET @id_serra_do_navio = (SELECT id FROM cidades WHERE nome = 'Serra do Navio');
SET @id_oiapoque = (SELECT id FROM cidades WHERE nome = 'Oiapoque');


-- 3. INSERÇÃO DE TAGS
-- Tags genéricas são inseridas e reutilizadas de outros estados (ON DUPLICATE KEY UPDATE).
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Arquitetura Antiga e Histórica'),
('Experiências Gastronômicas'),
('Aventura Extrema (Selva/Parque)'),
('Aventura Aquática (Caiaque/Natação)'),
('Infraestrutura para Crianças'),
('Festivais de Teatro e Música'),
('Lugares Únicos (Dunas e Natureza)'),
('Cultura de Fronteira')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_aventura_selva = (SELECT id FROM tags WHERE nome = 'Aventura Extrema (Selva/Parque)');
SET @tag_aventura_aquatica = (SELECT id FROM tags WHERE nome = 'Aventura Aquática (Caiaque/Natação)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Dunas e Natureza)');
SET @tag_fronteira = (SELECT id FROM tags WHERE nome = 'Cultura de Fronteira');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer
('Macapá: Lazer Urbano Completo e Gastronomia', 'Capital com shoppings, vida noturna, gastronomia moderna e eventos. O núcleo de entretenimento do Amapá.' , 180.00, 'Passeios e Lazer', @id_macapa),
('Santana: Lazer de Rio, Eventos Regionais e Família', 'Segunda maior cidade. Lazer de rio (Ilha de Santana, caiaque) e infraestrutura familiar com balneários.' , 100.00, 'Aguas e Calmaria', @id_santana),

-- Turismo Histórico
('Macapá: Fortaleza de São José e Marco Zero', 'Turismo histórico e cívico. O Forte, marco da ocupação militar, e o Marco Zero (Equador) para fotos e ciência.' , 180.00, 'Turismo Historico', @id_macapa),
('Serra do Navio: Vila Histórica da Mineração e Ecoturismo', 'Vila charmosa e planejada no estilo americano da época da mineração. Oferece ecoturismo de aventura (caminhada e cachoeiras).' , 120.00, 'Turismo Historico', @id_serra_do_navio),
('Mazagão Velho: Festa de São Tiago e Arquitetura Histórica', 'Famoso pela Festa de São Tiago, um auto religioso e folclórico. Possui a arquitetura histórica remanescente da transposição de Mazagão.' , 90.00, 'Turismo Historico', @id_mazagao),

-- Aventura e Adrenalina
('Laranjal do Jari: Aventura Extrema e Cultura Ribeirinha', 'Porta de entrada para o Vale do Jari. Cachoeira de Santo Antônio do Jari (ecoturismo). Contato forte com a cultura extrativista e ribeirinha.' , 150.00, 'Aventura e Adrenalina', @id_laranjal),
('Oiapoque: Fronteira e Natureza Única (Parque do Cabo Orange)', 'Cidade de fronteira com a Guiana Francesa. Abriga o Parque Nacional do Cabo Orange (encontro de águas doce e salgada e fauna) e a experiência binacional.' , 110.00, 'Roteiro Personalizado', @id_oiapoque);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_macapa_lazer = (SELECT id FROM destinos WHERE nome = 'Macapá: Lazer Urbano Completo e Gastronomia');
SET @dest_santana = (SELECT id FROM destinos WHERE nome = 'Santana: Lazer de Rio, Eventos Regionais e Família');
SET @dest_macapa_historia = (SELECT id FROM destinos WHERE nome = 'Macapá: Fortaleza de São José e Marco Zero');
SET @dest_serra_do_navio = (SELECT id FROM destinos WHERE nome = 'Serra do Navio: Vila Histórica da Mineração e Ecoturismo');
SET @dest_mazagao = (SELECT id FROM destinos WHERE nome = 'Mazagão Velho: Festa de São Tiago e Arquitetura Histórica');
SET @dest_laranjal = (SELECT id FROM destinos WHERE nome = 'Laranjal do Jari: Aventura Extrema e Cultura Ribeirinha');
SET @dest_oiapoque = (SELECT id FROM destinos WHERE nome = 'Oiapoque: Fronteira e Natureza Única (Parque do Cabo Orange)');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Macapá (Lazer)
(@dest_macapa_lazer, @tag_lazer_urbano),
(@dest_macapa_lazer, @tag_gastronomia),

-- Santana
(@dest_santana, @tag_aventura_aquatica),
(@dest_santana, @tag_criancas),

-- Macapá (História)
(@dest_macapa_historia, @tag_arquitetura_antiga),
(@dest_macapa_historia, @tag_lugares_unicos),

-- Serra do Navio
(@dest_serra_do_navio, @tag_arquitetura_antiga),
(@dest_serra_do_navio, @tag_aventura_selva),

-- Mazagão
(@dest_mazagao, @tag_arquitetura_antiga),
(@dest_mazagao, @tag_festivais),

-- Laranjal do Jari
(@dest_laranjal, @tag_aventura_selva),
(@dest_laranjal, @tag_gastronomia),

-- Oiapoque
(@dest_oiapoque, @tag_lugares_unicos),
(@dest_oiapoque, @tag_fronteira)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM AMAPÁ #################################
-- #######################################################################

-- #######################################################################
-- ############################# ESTADO: GOIÁS (GO) ########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Goiás', 'GO')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_go = (SELECT id FROM estados WHERE uf = 'GO');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_go).
INSERT INTO cidades (nome, id_estado) VALUES
('Goiânia', @id_go),
('Anápolis', @id_go),
('Caldas Novas', @id_go),
('Pirenópolis', @id_go),
('Cidade de Goiás', @id_go),
('Formosa', @id_go),
('São Domingos', @id_go),
('Corumbá de Goiás', @id_go)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_goiania = (SELECT id FROM cidades WHERE nome = 'Goiânia');
SET @id_anapolis = (SELECT id FROM cidades WHERE nome = 'Anápolis');
SET @id_caldas_novas = (SELECT id FROM cidades WHERE nome = 'Caldas Novas');
SET @id_pirenopolis = (SELECT id FROM cidades WHERE nome = 'Pirenópolis');
SET @id_cidade_de_goias = (SELECT id FROM cidades WHERE nome = 'Cidade de Goiás');
SET @id_formosa = (SELECT id FROM cidades WHERE nome = 'Formosa');
SET @id_sao_domingos = (SELECT id FROM cidades WHERE nome = 'São Domingos');
SET @id_corumba = (SELECT id FROM cidades WHERE nome = 'Corumbá de Goiás');


-- 3. INSERÇÃO DE TAGS
-- Tags baseadas nos perfis turísticos de Goiás.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Infraestrutura para Crianças'),
('Festivais de Teatro e Música'),
('Aventura Extrema (Cânions/Cavernas)'),
('Aventura em Natureza (Cachoeiras)'),
('Arquitetura Antiga e Histórica'),
('Turismo de Compras'),
('Aventura Subterrânea (Espeleologia)')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_aventura_extrema = (SELECT id FROM tags WHERE nome = 'Aventura Extrema (Cânions/Cavernas)');
SET @tag_aventura_cachoeiras = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Cachoeiras)');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_espeleologia = (SELECT id FROM tags WHERE nome = 'Aventura Subterrânea (Espeleologia)');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer
('Goiânia: Lazer Urbano Completo, Gastronomia e Moda', 'Capital com shoppings, vida noturna agitada, Parques Urbanos e o principal polo de turismo de compras de moda do Centro-Oeste.', 180.00, 'Passeios e Lazer', @id_goiania),
('Anápolis: Polo de Negócios e Lazer Urbano Moderno', 'Segundo polo econômico do estado, com infraestrutura moderna, shoppings e rede de bares, focado em lazer corporativo e local.', 110.00, 'Passeios e Lazer', @id_anapolis),
('Caldas Novas: O Maior Complexo Hidrotermal do Mundo', 'Famoso pelas águas quentes. Concentra clubes e parques aquáticos gigantes, ideais para lazer familiar e infraestrutura para crianças.', 200.00, 'Aguas e Calmaria', @id_caldas_novas),

-- Turismo Histórico
('Cidade de Goiás: História e Arquitetura Colonial (IPHAN)', 'Antiga capital do estado. Patrimônio Cultural da Humanidade pela UNESCO. Famosa por seu casario colonial, o Rio Vermelho e a Procissão do Fogaréu.', 100.00, 'Turismo Historico', @id_cidade_de_goias),

-- Aventura e Adrenalina
('Pirenópolis: Ecoturismo, Cachoeiras, Festivais e Charme', 'Cidade histórica próxima a Brasília e Goiânia. Famosa por dezenas de cachoeiras (como a do Abade), trilhas, cultura e festivais de música e cinema.', 150.00, 'Aventura e Adrenalina', @id_pirenopolis),
('Formosa: Aventura Extrema (Bungee Jump e Cavernas)', 'Destaque para ecoturismo, esportes radicais como Bungee Jump e Rapel (Salto do Itiquira, Lapa do Penhasco) e cânions.', 120.00, 'Aventura e Adrenalina', @id_formosa),
('São Domingos: Parque Estadual de Terra Ronca (Espeleologia)', 'Abriga um dos maiores complexos de cavernas da América Latina (Cavernas Angélica e Terra Ronca), sendo um destino de aventura subterrânea e espeleologia.', 90.00, 'Aventura e Adrenalina', @id_sao_domingos),
('Corumbá de Goiás: Aventura e Ecoturismo Próximo ao DF', 'Famoso pelo Salto Corumbá, um complexo com 7 quedas d\água, tirolesa e ecoturismo. Destino de fácil acesso a partir das capitais próximas.', 130.00, 'Aventura e Adrenalina', @id_corumba);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_goiania = (SELECT id FROM destinos WHERE nome = 'Goiânia: Lazer Urbano Completo, Gastronomia e Moda');
SET @dest_anapolis = (SELECT id FROM destinos WHERE nome = 'Anápolis: Polo de Negócios e Lazer Urbano Moderno');
SET @dest_caldas_novas = (SELECT id FROM destinos WHERE nome = 'Caldas Novas: O Maior Complexo Hidrotermal do Mundo');
SET @dest_cidade_goias = (SELECT id FROM destinos WHERE nome = 'Cidade de Goiás: História e Arquitetura Colonial (IPHAN)');
SET @dest_pirenopolis = (SELECT id FROM destinos WHERE nome = 'Pirenópolis: Ecoturismo, Cachoeiras, Festivais e Charme');
SET @dest_formosa = (SELECT id FROM destinos WHERE nome = 'Formosa: Aventura Extrema (Bungee Jump e Cavernas)');
SET @dest_sao_domingos = (SELECT id FROM destinos WHERE nome = 'São Domingos: Parque Estadual de Terra Ronca (Espeleologia)');
SET @dest_corumba = (SELECT id FROM destinos WHERE nome = 'Corumbá de Goiás: Aventura e Ecoturismo Próximo ao DF');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Goiânia
(@dest_goiania, @tag_lazer_urbano),
(@dest_goiania, @tag_gastronomia),
(@dest_goiania, @tag_compras),

-- Anápolis
(@dest_anapolis, @tag_lazer_urbano),

-- Caldas Novas
(@dest_caldas_novas, @tag_criancas),
(@dest_caldas_novas, @tag_aventura_cachoeiras), -- Representa águas naturais
(@dest_caldas_novas, @tag_lazer_urbano),

-- Cidade de Goiás
(@dest_cidade_goias, @tag_arquitetura_antiga),
(@dest_cidade_goias, @tag_gastronomia),
(@dest_cidade_goias, @tag_festivais),

-- Pirenópolis
(@dest_pirenopolis, @tag_aventura_cachoeiras),
(@dest_pirenopolis, @tag_arquitetura_antiga),
(@dest_pirenopolis, @tag_festivais),

-- Formosa
(@dest_formosa, @tag_aventura_extrema),
(@dest_formosa, @tag_aventura_cachoeiras),

-- São Domingos
(@dest_sao_domingos, @tag_espeleologia),
(@dest_sao_domingos, @tag_aventura_extrema),

-- Corumbá de Goiás
(@dest_corumba, @tag_aventura_cachoeiras),
(@dest_corumba, @tag_criancas)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ############################## FIM GOIÁS ##############################
-- #######################################################################

-- #######################################################################
-- ########################### ESTADO: TOCANTINS (TO) ########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Tocantins', 'TO')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_to = (SELECT id FROM estados WHERE uf = 'TO');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_to).
INSERT INTO cidades (nome, id_estado) VALUES
('Palmas', @id_to),
('Araguaína', @id_to),
('Lajeado', @id_to),
('Porto Nacional', @id_to),
('Mateiros', @id_to),
('Ponte Alta do Tocantins', @id_to),
('Natividade', @id_to),
('Dianópolis', @id_to)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_palmas = (SELECT id FROM cidades WHERE nome = 'Palmas');
SET @id_araguaina = (SELECT id FROM cidades WHERE nome = 'Araguaína');
SET @id_lajeado = (SELECT id FROM cidades WHERE nome = 'Lajeado');
SET @id_porto_nacional = (SELECT id FROM cidades WHERE nome = 'Porto Nacional');
SET @id_mateiros = (SELECT id FROM cidades WHERE nome = 'Mateiros');
SET @id_ponte_alta = (SELECT id FROM cidades WHERE nome = 'Ponte Alta do Tocantins');
SET @id_natividade = (SELECT id FROM cidades WHERE nome = 'Natividade');
SET @id_dianopolis = (SELECT id FROM cidades WHERE nome = 'Dianópolis');


-- 3. INSERÇÃO DE TAGS
-- Tags baseadas nos perfis turísticos do Tocantins.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Infraestrutura para Crianças'),
('Arquitetura Cívica e Planejada'),
('Arquitetura Antiga e Histórica'),
('Aventura Extrema (Selva/Parque)'),
('Aventura em Natureza (Praias Fluviais)'),
('Aventura Inesquecível (Parque Aquático Natural)')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_arquitetura_civica = (SELECT id FROM tags WHERE nome = 'Arquitetura Cívica e Planejada');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_selva = (SELECT id FROM tags WHERE nome = 'Aventura Extrema (Selva/Parque)');
SET @tag_praias_fluviais = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Praias Fluviais)');
SET @tag_parque_natural = (SELECT id FROM tags WHERE nome = 'Aventura Inesquecível (Parque Aquático Natural)');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer
('Palmas: Lazer Urbano, Arquitetura Cívica e Praias de Rio', 'Capital planejada com a melhor infraestrutura urbana, shoppings, gastronomia e lazer. Destaque para a Praia da Graciosa e a Praça dos Girassóis (maior da América Latina).' , 180.00, 'Passeios e Lazer', @id_palmas),
('Araguaína: Polo de Eventos, Comércio e Serviços do Norte', 'Segundo polo econômico do estado. Centro de eventos e comércio, com bares, restaurantes e o eixo de suporte logístico para o ecoturismo do Norte/Nordeste do Tocantins.' , 120.00, 'Passeios e Lazer', @id_araguaina),

-- Águas e Calmaria / Aventura
('Mateiros: Jalapão (Dunas, Fervedouros e Aventura)', 'Principal porta de entrada para o Parque Estadual do Jalapão. Famoso pelas Dunas de Areia, os Fervedouros (nascentes onde não se afunda) e a Cachoeira da Velha. Aventura e natureza únicas.', 250.00, 'Aventura e Adrenalina', @id_mateiros),
('Ponte Alta do Tocantins: Jalapão (Base da Expedição)', 'Uma das bases da Rota do Jalapão. Oferece cânions e cachoeiras, sendo essencial para roteiros mais completos de aventura e ecoturismo no Parque Estadual.' , 150.00, 'Aventura e Adrenalina', @id_ponte_alta),
('Lajeado: Aventuras, Tirolesa e Praias Fluviais (Próximo à Capital)', 'Famosa pela Serra do Lajeado, ideal para tirolesa, trilhas e vistas panorâmicas (Morro do Segredo). Possui praias fluviais no Rio Tocantins (Praia do Segredo) e fica muito próxima a Palmas.' , 100.00, 'Aventura e Adrenalina', @id_lajeado),
('Porto Nacional: Lazer Fluvial e Base para Ecoturismo', 'Conhecida por suas praias fluviais na temporada, funcionando como um grande balneário e parque aquático natural. É base de apoio para o ecoturismo do Sudeste do estado.' , 110.00, 'Aguas e Calmaria', @id_porto_nacional),

-- Turismo Histórico
('Natividade: Arquitetura Antiga, Patrimônio e Festivais', 'Cidade histórica com casario colonial preservado, mineração e produção de joias. Famosa pelas festas tradicionais e pela culinária típica.' , 90.00, 'Turismo Historico', @id_natividade),
('Dianópolis: Aventura em Natureza e Arquitetura Histórica', 'Famosa por suas grutas e sítios históricos (arquitetura da região sudeste) e pela proximidade com a Caverna da Mão Pelada, uma atração de aventura.' , 80.00, 'Turismo Historico', @id_dianopolis);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_palmas = (SELECT id FROM destinos WHERE nome = 'Palmas: Lazer Urbano, Arquitetura Cívica e Praias de Rio');
SET @dest_araguaina = (SELECT id FROM destinos WHERE nome = 'Araguaína: Polo de Eventos, Comércio e Serviços do Norte');
SET @dest_mateiros = (SELECT id FROM destinos WHERE nome = 'Mateiros: Jalapão (Dunas, Fervedouros e Aventura)');
SET @dest_ponte_alta = (SELECT id FROM destinos WHERE nome = 'Ponte Alta do Tocantins: Jalapão (Base da Expedição)');
SET @dest_lajeado = (SELECT id FROM destinos WHERE nome = 'Lajeado: Aventuras, Tirolesa e Praias Fluviais (Próximo à Capital)');
SET @dest_porto_nacional = (SELECT id FROM destinos WHERE nome = 'Porto Nacional: Lazer Fluvial e Base para Ecoturismo');
SET @dest_natividade = (SELECT id FROM destinos WHERE nome = 'Natividade: Arquitetura Antiga, Patrimônio e Festivais');
SET @dest_dianopolis = (SELECT id FROM destinos WHERE nome = 'Dianópolis: Aventura em Natureza e Arquitetura Histórica');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Palmas
(@dest_palmas, @tag_lazer_urbano),
(@dest_palmas, @tag_gastronomia),
(@dest_palmas, @tag_arquitetura_civica),

-- Araguaína
(@dest_araguaina, @tag_lazer_urbano),
(@dest_araguaina, @tag_gastronomia),

-- Mateiros (Jalapão)
(@dest_mateiros, @tag_aventura_selva),
(@dest_mateiros, @tag_parque_natural),
(@dest_mateiros, @tag_criancas),

-- Ponte Alta (Jalapão)
(@dest_ponte_alta, @tag_aventura_selva),
(@dest_ponte_alta, @tag_parque_natural),

-- Lajeado
(@dest_lajeado, @tag_praias_fluviais),
(@dest_lajeado, @tag_aventura_selva),

-- Porto Nacional
(@dest_porto_nacional, @tag_praias_fluviais),
(@dest_porto_nacional, @tag_parque_natural),
(@dest_porto_nacional, @tag_criancas),

-- Natividade
(@dest_natividade, @tag_arquitetura_antiga),
(@dest_natividade, @tag_gastronomia),

-- Dianópolis
(@dest_dianopolis, @tag_arquitetura_antiga),
(@dest_dianopolis, @tag_aventura_selva)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ############################## FIM TOCANTINS ############################
-- #######################################################################

-- #######################################################################
-- ########################### ESTADO: PARANÁ (PR) ##########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Paraná', 'PR')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_pr = (SELECT id FROM estados WHERE uf = 'PR');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_pr).
INSERT INTO cidades (nome, id_estado) VALUES
('Curitiba', @id_pr),
('Foz do Iguaçu', @id_pr),
('Londrina', @id_pr),
('Ponta Grossa', @id_pr),
('Lapa', @id_pr),
('Maringá', @id_pr),
('Guaraqueçaba', @id_pr)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_curitiba = (SELECT id FROM cidades WHERE nome = 'Curitiba');
SET @id_foz = (SELECT id FROM cidades WHERE nome = 'Foz do Iguaçu');
SET @id_londrina = (SELECT id FROM cidades WHERE nome = 'Londrina');
SET @id_ponta_grossa = (SELECT id FROM cidades WHERE nome = 'Ponta Grossa');
SET @id_lapa = (SELECT id FROM cidades WHERE nome = 'Lapa');
SET @id_maringa = (SELECT id FROM cidades WHERE nome = 'Maringá');
SET @id_guaraquecaba = (SELECT id FROM cidades WHERE nome = 'Guaraqueçaba');


-- 3. INSERÇÃO DE TAGS
-- Tags baseadas nos perfis turísticos do Paraná.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura Inesquecível'),
('Turismo de Compras'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Festivais de Teatro e Música'),
('Parques Aquáticos Famosos')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_inesquecivel = (SELECT id FROM tags WHERE nome = 'Aventura Inesquecível');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_parques_aquaticos = (SELECT id FROM tags WHERE nome = 'Parques Aquáticos Famosos');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer
('Curitiba: Lazer Urbano Completo, Cultura e Imigração', 'Capital com shoppings, gastronomia de alto padrão, museus (MON) e parques temáticos sobre as etnias de imigrantes.' , 180.00, 'Passeios e Lazer', @id_curitiba),
('Londrina: Polo de Eventos, Lazer Urbano e Festivais', 'Centro econômico do Norte Paranaense, com vida noturna, grandes eventos e o charme do Lago Igapó.' , 120.00, 'Passeios e Lazer', @id_londrina),
('Maringá: Infraestrutura Moderna, Gastronomia e Parque Aquático', 'Conhecida pela arquitetura arrojada (Catedral) e infraestrutura de lazer, incluindo um famoso parque aquático e gastronomia de qualidade.' , 140.00, 'Passeios e Lazer', @id_maringa),

-- Aventura e Adrenalina
('Foz do Iguaçu: Cataratas, Compras e Aventura Internacional', 'Turismo internacional com as Cataratas do Iguaçu, compras no Paraguai e experiências radicais como o Macuco Safari.' , 200.00, 'Aventura e Adrenalina', @id_foz),
('Guaraqueçaba: Ecoturismo de Selva e Baía (Natureza Única)', 'Destino de ecoturismo intacto, ideal para observação de fauna (golfinhos na Ilha das Peças) e exploração da Baía de Paranaguá.' , 130.00, 'Aguas e Calmaria', @id_guaraquecaba),

-- Turismo Histórico
('Lapa: Rota Histórica, Cerco da Lapa e Arquitetura Antiga', 'Cidade histórica, palco do Cerco da Lapa. Possui casario preservado e é famosa por seu artesanato em Palha de Milho.' , 90.00, 'Turismo Historico', @id_lapa),

-- Roteiro Personalizado/Atrações Únicas
('Ponta Grossa: Formações Geológicas e Cultura Holandesa', 'Atrativos geológicos únicos no Parque Estadual de Vila Velha (Furnas) e o Parque Histórico de Carambeí (Museu a céu aberto da imigração holandesa).' , 100.00, 'Roteiro Personalizado', @id_ponta_grossa);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_curitiba = (SELECT id FROM destinos WHERE nome = 'Curitiba: Lazer Urbano Completo, Cultura e Imigração');
SET @dest_londrina = (SELECT id FROM destinos WHERE nome = 'Londrina: Polo de Eventos, Lazer Urbano e Festivais');
SET @dest_maringa = (SELECT id FROM destinos WHERE nome = 'Maringá: Infraestrutura Moderna, Gastronomia e Parque Aquático');
SET @dest_foz = (SELECT id FROM destinos WHERE nome = 'Foz do Iguaçu: Cataratas, Compras e Aventura Internacional');
SET @dest_guaraquecaba = (SELECT id FROM destinos WHERE nome = 'Guaraqueçaba: Ecoturismo de Selva e Baía (Natureza Única)');
SET @dest_lapa = (SELECT id FROM destinos WHERE nome = 'Lapa: Rota Histórica, Cerco da Lapa e Arquitetura Antiga');
SET @dest_ponta_grossa = (SELECT id FROM destinos WHERE nome = 'Ponta Grossa: Formações Geológicas e Cultura Holandesa');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Curitiba
(@dest_curitiba, @tag_lazer_urbano),
(@dest_curitiba, @tag_gastronomia),
(@dest_curitiba, @tag_compras),
(@dest_curitiba, @tag_festivais),

-- Londrina
(@dest_londrina, @tag_lazer_urbano),
(@dest_londrina, @tag_festivais),

-- Maringá
(@dest_maringa, @tag_parques_aquaticos),
(@dest_maringa, @tag_criancas),
(@dest_maringa, @tag_gastronomia),

-- Foz do Iguaçu
(@dest_foz, @tag_aventura_inesquecivel),
(@dest_foz, @tag_lugares_unicos),
(@dest_foz, @tag_compras),
(@dest_foz, @tag_criancas),

-- Guaraqueçaba
(@dest_guaraquecaba, @tag_lugares_unicos),
(@dest_guaraquecaba, @tag_aventura_inesquecivel),

-- Lapa
(@dest_lapa, @tag_arquitetura_antiga),

-- Ponta Grossa
(@dest_ponta_grossa, @tag_lugares_unicos),
(@dest_ponta_grossa, @tag_arquitetura_antiga)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ############################## FIM PARANÁ ###############################
-- #######################################################################

-- #######################################################################
-- ######################### ESTADO: MINAS GERAIS (MG) #######################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Minas Gerais', 'MG')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_mg = (SELECT id FROM estados WHERE uf = 'MG');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_mg).
INSERT INTO cidades (nome, id_estado) VALUES
('Belo Horizonte', @id_mg),
('Uberlândia', @id_mg),
('Ouro Preto', @id_mg),
('São João del Rei', @id_mg),
('Capitólio', @id_mg),
('Poços de Caldas', @id_mg),
('São Thomé das Letras', @id_mg)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_bh = (SELECT id FROM cidades WHERE nome = 'Belo Horizonte');
SET @id_uberlandia = (SELECT id FROM cidades WHERE nome = 'Uberlândia');
SET @id_ouro_preto = (SELECT id FROM cidades WHERE nome = 'Ouro Preto');
SET @id_sao_joao = (SELECT id FROM cidades WHERE nome = 'São João del Rei');
SET @id_capitolio = (SELECT id FROM cidades WHERE nome = 'Capitólio');
SET @id_pocos_caldas = (SELECT id FROM cidades WHERE nome = 'Poços de Caldas');
SET @id_sao_thome = (SELECT id FROM cidades WHERE nome = 'São Thomé das Letras');


-- 3. INSERÇÃO DE TAGS
-- Tags baseadas nos perfis turísticos de Minas Gerais.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Cânions/Cachoeiras)'),
('Lugares Únicos (História/Esoterismo)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Arquitetura Cívica e Planejada'),
('Turismo de Saúde e Bem-Estar')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Cânions/Cachoeiras)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (História/Esoterismo)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_arquitetura_civica = (SELECT id FROM tags WHERE nome = 'Arquitetura Cívica e Planejada');
SET @tag_bem_estar = (SELECT id FROM tags WHERE nome = 'Turismo de Saúde e Bem-Estar');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Gastronomia
('Belo Horizonte: Capital dos Botecos, Pampulha e Cultura', 'Principal centro urbano. Famosa pela alta gastronomia, vida noturna agitada e pelo Complexo da Pampulha (arquitetura moderna de Niemeyer).' , 180.00, 'Passeios e Lazer', @id_bh),
('Uberlândia: Polo de Comércio, Eventos e Lazer Urbano', 'Maior cidade do Triângulo Mineiro. Foco em negócios, eventos de grande porte, infraestrutura moderna e bom comércio.' , 120.00, 'Passeios e Lazer', @id_uberlandia),

-- Turismo Histórico
('Ouro Preto: Patrimônio Histórico Mundial e Arte Barroca', 'Ex-capital e Patrimônio Mundial da UNESCO. Centro da arte barroca, famoso pelo casario colonial, igrejas e museus históricos. Polo de festivais de Inverno.' , 150.00, 'Turismo Historico', @id_ouro_preto),
('São João del Rei: História, Maria Fumaça e Cultura Ferroviária', 'Cidade histórica com forte apelo em arquitetura barroca e pela Maria Fumaça, que a liga a Tiradentes. É um centro cultural e artesanal.' , 110.00, 'Turismo Historico', @id_sao_joao),

-- Aventura e Adrenalina / Natureza
('Capitólio: Cânions, Lagos de Furnas e Aventura (Serra da Canastra)', 'Famosa pelos Cânions do Lago de Furnas (\"Mar de Minas\"), passeios de lancha e cachoeiras. Base para a Serra da Canastra (Queijo Canastra e Casca D’Anta).' , 220.00, 'Aventura e Adrenalina', @id_capitolio),

-- Roteiro Personalizado/Atrações Únicas / Família
('Poços de Caldas: Parques, Lazer Familiar e Águas Termais', 'Cidade com grande infraestrutura de lazer, ideal para famílias. Destaque para o Parque Temático Walter World, teleférico e as famosas Termas Antônio Carlos.' , 140.00, 'Roteiro Personalizado', @id_pocos_caldas),
('São Thomé das Letras: Esoterismo, Lendas e Paisagens Inesquecíveis', 'Conhecida por ser a Mística de Minas, com grutas, lendas e paisagens de tirar o fôlego (Casa da Pirâmide, Cachoeiras). Foco no turismo esotérico e de contemplação.' , 90.00, 'Roteiro Personalizado', @id_sao_thome);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_bh = (SELECT id FROM destinos WHERE nome = 'Belo Horizonte: Capital dos Botecos, Pampulha e Cultura');
SET @dest_uberlandia = (SELECT id FROM destinos WHERE nome = 'Uberlândia: Polo de Comércio, Eventos e Lazer Urbano');
SET @dest_ouro_preto = (SELECT id FROM destinos WHERE nome = 'Ouro Preto: Patrimônio Histórico Mundial e Arte Barroca');
SET @dest_sao_joao = (SELECT id FROM destinos WHERE nome = 'São João del Rei: História, Maria Fumaça e Cultura Ferroviária');
SET @dest_capitolio = (SELECT id FROM destinos WHERE nome = 'Capitólio: Cânions, Lagos de Furnas e Aventura (Serra da Canastra)');
SET @dest_pocos_caldas = (SELECT id FROM destinos WHERE nome = 'Poços de Caldas: Parques, Lazer Familiar e Águas Termais');
SET @dest_sao_thome = (SELECT id FROM destinos WHERE nome = 'São Thomé das Letras: Esoterismo, Lendas e Paisagens Inesquecíveis');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Belo Horizonte
(@dest_bh, @tag_lazer_urbano),
(@dest_bh, @tag_gastronomia),
(@dest_bh, @tag_arquitetura_civica),
(@dest_bh, @tag_bem_estar),

-- Uberlândia
(@dest_uberlandia, @tag_lazer_urbano),
(@dest_uberlandia, @tag_compras),

-- Ouro Preto
(@dest_ouro_preto, @tag_arquitetura_antiga),
(@dest_ouro_preto, @tag_lugares_unicos),

-- São João del Rei
(@dest_sao_joao, @tag_arquitetura_antiga),
(@dest_sao_joao, @tag_lugares_unicos),

-- Capitólio
(@dest_capitolio, @tag_aventura_natureza),
(@dest_capitolio, @tag_gastronomia),
(@dest_capitolio, @tag_lugares_unicos),

-- Poços de Caldas
(@dest_pocos_caldas, @tag_criancas),
(@dest_pocos_caldas, @tag_bem_estar),
(@dest_pocos_caldas, @tag_lugares_unicos),

-- São Thomé das Letras
(@dest_sao_thome, @tag_lugares_unicos),
(@dest_sao_thome, @tag_aventura_natureza)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM MINAS GERAIS ##########################
-- #######################################################################

-- #######################################################################
-- ####################### ESTADO: RIO GRANDE DO SUL (RS) ######################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Rio Grande do Sul', 'RS')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_rs = (SELECT id FROM estados WHERE uf = 'RS');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_rs).
INSERT INTO cidades (nome, id_estado) VALUES
('Porto Alegre', @id_rs),
('Gramado', @id_rs),
('Canela', @id_rs),
('Bento Gonçalves', @id_rs),
('Cambará do Sul', @id_rs),
('Capão da Canoa', @id_rs),
('Nova Petrópolis', @id_rs)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_porto_alegre = (SELECT id FROM cidades WHERE nome = 'Porto Alegre');
SET @id_gramado = (SELECT id FROM cidades WHERE nome = 'Gramado');
SET @id_canela = (SELECT id FROM cidades WHERE nome = 'Canela');
SET @id_bento_goncalves = (SELECT id FROM cidades WHERE nome = 'Bento Gonçalves');
SET @id_cambara = (SELECT id FROM cidades WHERE nome = 'Cambará do Sul');
SET @id_capao = (SELECT id FROM cidades WHERE nome = 'Capão da Canoa');
SET @id_nova_petropolis = (SELECT id FROM cidades WHERE nome = 'Nova Petrópolis');


-- 3. INSERÇÃO DE TAGS
-- Tags baseadas nos perfis turísticos do Rio Grande do Sul.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Montanha/Cânions)'),
('Lugares Únicos (Natureza/Temático)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_montanha = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Montanha/Cânions)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Temático)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_parques_tematicos = (SELECT id FROM tags WHERE nome = 'Parques Temáticos Famosos');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Temático
('Gramado: Lazer, Parques Temáticos e Eventos de Inverno', 'O principal polo turístico da Serra Gaúcha. Famosa pelo Natal Luz, Festival de Cinema, gastronomia e parques temáticos (Mini Mundo, Snowland).' , 250.00, 'Passeios e Lazer', @id_gramado),
('Canela: Parques de Aventura, Neve e Natureza', 'Vizinha de Gramado, com foco em parques de aventura (Alpen Park) e belezas naturais, como a Cascata do Caracol e o Parque da Ferradura. Completa o roteiro da Serra.' , 180.00, 'Passeios e Lazer', @id_canela),
('Porto Alegre: Capital, Gastronomia e Cultura', 'Centro urbano completo com museus interativos (PUCRS), gastronomia diversificada, arquitetura antiga no Centro Histórico e o novo Cais Embarcadero.' , 150.00, 'Passeios e Lazer', @id_porto_alegre),

-- Roteiro Personalizado/Temático
('Bento Gonçalves: Rota do Vinho, Gastronomia Italiana e Arquitetura', 'Coração do Vale dos Vinhedos. Foco no enoturismo, degustações, culinária italiana e o passeio de Maria Fumaça. Cidade com forte apelo cultural e gastronômico.' , 160.00, 'Roteiro Personalizado', @id_bento_goncalves),
('Nova Petrópolis: O Jardim da Serra, Labirinto Verde e Cultura Alemã', 'Conhecida pela Praça das Flores, o Labirinto Verde, malharias (compras) e pela arquitetura e gastronomia alemã. Ideal para lazer familiar e compras de inverno.' , 100.00, 'Roteiro Personalizado', @id_nova_petropolis),
('Capão da Canoa: Litoral Gaúcho, Festivais e Lazer de Praia', 'A principal e mais estruturada cidade do Litoral Norte. Foco em praias urbanizadas, grandes eventos de verão (festivais de música) e bom comércio.' , 90.00, 'Aguas e Calmaria', @id_capao),

-- Aventura e Adrenalina
('Cambará do Sul: Cânions do Itaimbezinho e Fortaleza', 'Capital dos Cânions do Sul do Brasil. Foco em ecoturismo, trilhas e paisagens inesquecíveis no Parque Nacional de Aparados da Serra.' , 130.00, 'Aventura e Adrenalina', @id_cambara);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_gramado = (SELECT id FROM destinos WHERE nome = 'Gramado: Lazer, Parques Temáticos e Eventos de Inverno');
SET @dest_canela = (SELECT id FROM destinos WHERE nome = 'Canela: Parques de Aventura, Neve e Natureza');
SET @dest_porto_alegre = (SELECT id FROM destinos WHERE nome = 'Porto Alegre: Capital, Gastronomia e Cultura');
SET @dest_bento = (SELECT id FROM destinos WHERE nome = 'Bento Gonçalves: Rota do Vinho, Gastronomia Italiana e Arquitetura');
SET @dest_nova_petropolis = (SELECT id FROM destinos WHERE nome = 'Nova Petrópolis: O Jardim da Serra, Labirinto Verde e Cultura Alemã');
SET @dest_capao = (SELECT id FROM destinos WHERE nome = 'Capão da Canoa: Litoral Gaúcho, Festivais e Lazer de Praia');
SET @dest_cambara = (SELECT id FROM destinos WHERE nome = 'Cambará do Sul: Cânions do Itaimbezinho e Fortaleza');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Gramado
(@dest_gramado, @tag_parques_tematicos),
(@dest_gramado, @tag_gastronomia),
(@dest_gramado, @tag_criancas),
(@dest_gramado, @tag_compras),
(@dest_gramado, @tag_lugares_unicos),

-- Canela
(@dest_canela, @tag_parques_tematicos),
(@dest_canela, @tag_aventura_montanha),
(@dest_canela, @tag_criancas),

-- Porto Alegre
(@dest_porto_alegre, @tag_lazer_urbano),
(@dest_porto_alegre, @tag_gastronomia),
(@dest_porto_alegre, @tag_arquitetura_antiga),
(@dest_porto_alegre, @tag_festivais),

-- Bento Gonçalves
(@dest_bento, @tag_gastronomia),
(@dest_bento, @tag_arquitetura_antiga),
(@dest_bento, @tag_lugares_unicos),

-- Nova Petrópolis
(@dest_nova_petropolis, @tag_criancas),
(@dest_nova_petropolis, @tag_compras),
(@dest_nova_petropolis, @tag_gastronomia),

-- Capão da Canoa
(@dest_capao, @tag_festivais),
(@dest_capao, @tag_lazer_urbano),

-- Cambará do Sul
(@dest_cambara, @tag_aventura_montanha),
(@dest_cambara, @tag_lugares_unicos)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM RIO GRANDE DO SUL #########################
-- #######################################################################

-- #######################################################################
-- ####################### ESTADO: SANTA CATARINA (SC) #######################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Santa Catarina', 'SC')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_sc = (SELECT id FROM estados WHERE uf = 'SC');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_sc).
INSERT INTO cidades (nome, id_estado) VALUES
('Florianópolis', @id_sc),
('Penha', @id_sc),
('Balneário Camboriú', @id_sc),
('Blumenau', @id_sc),
('São Joaquim', @id_sc),
('Joinville', @id_sc),
('Nova Veneza', @id_sc)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_floripa = (SELECT id FROM cidades WHERE nome = 'Florianópolis');
SET @id_penha = (SELECT id FROM cidades WHERE nome = 'Penha');
SET @id_balneario = (SELECT id FROM cidades WHERE nome = 'Balneário Camboriú');
SET @id_blumenau = (SELECT id FROM cidades WHERE nome = 'Blumenau');
SET @id_sao_joaquim = (SELECT id FROM cidades WHERE nome = 'São Joaquim');
SET @id_joinville = (SELECT id FROM cidades WHERE nome = 'Joinville');
SET @id_nova_veneza = (SELECT id FROM cidades WHERE nome = 'Nova Veneza');


-- 3. INSERÇÃO DE TAGS
-- Tags baseadas nos perfis turísticos de Santa Catarina.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Praia/Serra)'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Praia/Serra)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_parques_tematicos = (SELECT id FROM tags WHERE nome = 'Parques Temáticos Famosos');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Parques Temáticos
('Penha: Beto Carrero World e Praias', 'Sede do Beto Carrero World, o maior parque temático da América Latina, com brinquedos radicais e shows. Possui praias de mar aberto ideais para quem busca tranquilidade.' , 200.00, 'Passeios e Lazer', @id_penha),
('Balneário Camboriú: Lazer, Vida Noturna e Arranha-céus', 'Uma das cidades mais badaladas do Brasil, famosa por seus arranha-céus, vida noturna agitada e a praia central alargada. Possui o Parque Unipraias e o Cristo Luz.' , 220.00, 'Passeios e Lazer', @id_balneario),
('Florianópolis: Praias, Vida Noturna e Fortalezas Históricas', 'A capital (Ilha da Magia) oferece praias diversas (Jurerê Internacional, Campeche), forte lazer urbano e vida noturna, além de fortalezas históricas e alta gastronomia (ostras em Ribeirão da Ilha).' , 180.00, 'Passeios e Lazer', @id_floripa),

-- Roteiro Personalizado/Temático
('Blumenau: Oktoberfest, Rota Cervejeira e Cultura Alemã', 'Principal polo do Vale Europeu, famosa pela Oktoberfest e arquitetura germânica (Vila Germânica). Centro de compras (malharias) e da Rota Cervejeira.' , 150.00, 'Roteiro Personalizado', @id_blumenau),
('Joinville: Festival de Dança, Museus e Lazer Rural', 'Conhecida como a Cidade das Flores e a Capital Nacional da Dança (sediando o Festival de Dança). Possui museus importantes e forte apelo em lazer familiar e rural.' , 110.00, 'Roteiro Personalizado', @id_joinville),
('Nova Veneza: Arquitetura e Gastronomia Italiana', 'Preserva fielmente a cultura italiana, com réplica da Gôndola Lucille. É um destaque gastronômico para culinária italiana autêntica.' , 100.00, 'Roteiro Personalizado', @id_nova_veneza),

-- Aventura e Adrenalina / Natureza
('São Joaquim: Neve, Vinícolas de Altitude e Turismo Rural', 'Principal polo do turismo de frio no Brasil. Famosa pela chance de neve no inverno, pelos vinhos de altitude (vinícolas) e pelo ecoturismo de serra (Serra do Rio do Rastro - cidade vizinha).' , 140.00, 'Aventura e Adrenalina', @id_sao_joaquim);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_penha = (SELECT id FROM destinos WHERE nome = 'Penha: Beto Carrero World e Praias');
SET @dest_balneario = (SELECT id FROM destinos WHERE nome = 'Balneário Camboriú: Lazer, Vida Noturna e Arranha-céus');
SET @dest_floripa = (SELECT id FROM destinos WHERE nome = 'Florianópolis: Praias, Vida Noturna e Fortalezas Históricas');
SET @dest_blumenau = (SELECT id FROM destinos WHERE nome = 'Blumenau: Oktoberfest, Rota Cervejeira e Cultura Alemã');
SET @dest_joinville = (SELECT id FROM destinos WHERE nome = 'Joinville: Festival de Dança, Museus e Lazer Rural');
SET @dest_nova_veneza = (SELECT id FROM destinos WHERE nome = 'Nova Veneza: Arquitetura e Gastronomia Italiana');
SET @dest_sao_joaquim = (SELECT id FROM destinos WHERE nome = 'São Joaquim: Neve, Vinícolas de Altitude e Turismo Rural');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Penha
(@dest_penha, @tag_parques_tematicos),
(@dest_penha, @tag_criancas),
(@dest_penha, @tag_aventura_natureza),

-- Balneário Camboriú
(@dest_balneario, @tag_lazer_urbano),
(@dest_balneario, @tag_aventura_natureza),
(@dest_balneario, @tag_lugares_unicos),

-- Florianópolis
(@dest_floripa, @tag_lazer_urbano),
(@dest_floripa, @tag_gastronomia),
(@dest_floripa, @tag_arquitetura_antiga),
(@dest_floripa, @tag_aventura_natureza),

-- Blumenau
(@dest_blumenau, @tag_gastronomia),
(@dest_blumenau, @tag_festivais),
(@dest_blumenau, @tag_compras),
(@dest_blumenau, @tag_arquitetura_antiga),

-- Joinville
(@dest_joinville, @tag_festivais),
(@dest_joinville, @tag_criancas),
(@dest_joinville, @tag_lazer_urbano),

-- Nova Veneza
(@dest_nova_veneza, @tag_gastronomia),
(@dest_nova_veneza, @tag_arquitetura_antiga),

-- São Joaquim
(@dest_sao_joaquim, @tag_aventura_natureza),
(@dest_sao_joaquim, @tag_gastronomia),
(@dest_sao_joaquim, @tag_lugares_unicos)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ######################### FIM SANTA CATARINA ##########################
-- #######################################################################

-- #######################################################################
-- ########################### ESTADO: PARAÍBA (PB) ##########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Paraíba', 'PB')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_pb = (SELECT id FROM estados WHERE uf = 'PB');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_pb).
INSERT INTO cidades (nome, id_estado) VALUES
('João Pessoa', @id_pb),
('Campina Grande', @id_pb),
('Cabedelo', @id_pb),
('Conde', @id_pb),
('Bananeiras', @id_pb),
('Ingá', @id_pb)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_joao_pessoa = (SELECT id FROM cidades WHERE nome = 'João Pessoa');
SET @id_campina_grande = (SELECT id FROM cidades WHERE nome = 'Campina Grande');
SET @id_cabedelo = (SELECT id FROM cidades WHERE nome = 'Cabedelo');
SET @id_conde = (SELECT id FROM cidades WHERE nome = 'Conde');
SET @id_bananeiras = (SELECT id FROM cidades WHERE nome = 'Bananeiras');
SET @id_inga = (SELECT id FROM cidades WHERE nome = 'Ingá');


-- 3. INSERÇÃO DE TAGS
-- Tags baseadas nos perfis turísticos da Paraíba.
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Litoral/Serra)'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos'),
('Eventos de Grande Porte')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Serra)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_eventos = (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Eventos
('Campina Grande: O Maior São João do Mundo e Lazer Urbano', 'Rainha da Borborema e sede do Maior São João do Mundo (megaevento junino). Forte lazer urbano (shoppings), parques e vida noturna.' , 120.00, 'Passeios e Lazer', @id_campina_grande),
('João Pessoa: Lazer Urbano, Gastronomia e Praias Urbanas', 'Capital com orla urbanizada e bem estruturada (Tambaba, Bessa), com forte lazer urbano, vida noturna, shoppings e gastronomia. Famosa pelo pôr do sol na Praia do Jacaré.' , 140.00, 'Passeios e Lazer', @id_joao_pessoa),
('Cabedelo: Fortalezas Históricas, Praias e Passeio de Barco', 'Cidade vizinha à capital, famosa pelo pôr do sol no Rio Paraíba (Praia do Jacaré, com o Bolero de Ravel) e pela Fortaleza de Santa Catarina (história). Praias como Camboinhas e Areia Vermelha.' , 110.00, 'Passeios e Lazer', @id_cabedelo),

-- Aventura e Adrenalina / Natureza
('Conde: Praias Selvagens e Aventura (Tambaba e Coqueirinho)', 'Foco nas praias selvagens e piscinas naturais do Litoral Sul, com destaque para a famosa praia naturista de Tambaba e a beleza de Coqueirinho. Possui grandes resorts com lazer aquático.' , 150.00, 'Aventura e Adrenalina', @id_conde),

-- Roteiro Personalizado/Temático
('Bananeiras: Rota da Cachaça, Brejo e Arquitetura Antiga', 'Polo do Brejo Paraibano, conhecido pela Rota da Cachaça (visita a engenhos famosos, como o Vaca Brava), festivais gastronômicos e arquitetura colonial preservada.' , 90.00, 'Roteiro Personalizado', @id_bananeiras),
('Ingá: Pedra do Ingá (Itacoatiara) e Arqueologia', 'Atrativo único no Cariri paraibano, com a impressionante Pedra do Ingá (Itacoatiara), um sítio arqueológico com inscrições rupestres únicas. Foco em turismo histórico e esotérico.' , 80.00, 'Roteiro Personalizado', @id_inga);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_campina = (SELECT id FROM destinos WHERE nome = 'Campina Grande: O Maior São João do Mundo e Lazer Urbano');
SET @dest_joao_pessoa = (SELECT id FROM destinos WHERE nome = 'João Pessoa: Lazer Urbano, Gastronomia e Praias Urbanas');
SET @dest_cabedelo = (SELECT id FROM destinos WHERE nome = 'Cabedelo: Fortalezas Históricas, Praias e Passeio de Barco');
SET @dest_conde = (SELECT id FROM destinos WHERE nome = 'Conde: Praias Selvagens e Aventura (Tambaba e Coqueirinho)');
SET @dest_bananeiras = (SELECT id FROM destinos WHERE nome = 'Bananeiras: Rota da Cachaça, Brejo e Arquitetura Antiga');
SET @dest_inga = (SELECT id FROM destinos WHERE nome = 'Ingá: Pedra do Ingá (Itacoatiara) e Arqueologia');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Campina Grande
(@dest_campina, @tag_eventos),
(@dest_campina, @tag_lazer_urbano),
(@dest_campina, @tag_criancas),
(@dest_campina, @tag_compras),

-- João Pessoa
(@dest_joao_pessoa, @tag_lazer_urbano),
(@dest_joao_pessoa, @tag_gastronomia),
(@dest_joao_pessoa, @tag_aventura_natureza),
(@dest_joao_pessoa, @tag_lugares_unicos),

-- Cabedelo
(@dest_cabedelo, @tag_lugares_unicos),
(@dest_cabedelo, @tag_arquitetura_antiga),
(@dest_cabedelo, @tag_aventura_natureza),

-- Conde
(@dest_conde, @tag_aventura_natureza),
(@dest_conde, @tag_criancas),
(@dest_conde, @tag_lugares_unicos),

-- Bananeiras
(@dest_bananeiras, @tag_gastronomia),
(@dest_bananeiras, @tag_arquitetura_antiga),

-- Ingá
(@dest_inga, @tag_lugares_unicos),
(@dest_inga, @tag_arquitetura_antiga)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM PARAÍBA ###############################
-- #######################################################################

-- #######################################################################
-- ############################ ESTADO: BAHIA (BA) ###########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Bahia', 'BA')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_ba = (SELECT id FROM estados WHERE uf = 'BA');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_ba).
INSERT INTO cidades (nome, id_estado) VALUES
('Salvador', @id_ba),
('Porto Seguro', @id_ba),
('Lençóis', @id_ba),
('Mata de São João', @id_ba),
('Ilhéus', @id_ba),
('Itacaré', @id_ba),
('Cairu', @id_ba)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_salvador = (SELECT id FROM cidades WHERE nome = 'Salvador');
SET @id_porto_seguro = (SELECT id FROM cidades WHERE nome = 'Porto Seguro');
SET @id_lencois = (SELECT id FROM cidades WHERE nome = 'Lençóis');
SET @id_mata_sao_joao = (SELECT id FROM cidades WHERE nome = 'Mata de São João');
SET @id_ilheus = (SELECT id FROM cidades WHERE nome = 'Ilhéus');
SET @id_itacare = (SELECT id FROM cidades WHERE nome = 'Itacaré');
SET @id_cairu = (SELECT id FROM cidades WHERE nome = 'Cairu');


-- 3. INSERÇÃO DE TAGS (Reutilizando as tags já criadas ou inserindo novas, se necessário)
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Litoral/Serra)'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos'),
('Eventos de Grande Porte')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Serra)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_eventos = (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Eventos
('Salvador: Cultura, Lazer Urbano e Carnaval', 'Capital da Bahia, com lazer urbano completo, forte gastronomia, vida noturna, Pelourinho (história) e grandes eventos (Carnaval, Micareta).' , 160.00, 'Passeios e Lazer', @id_salvador),
('Porto Seguro/Arraial d\'Ajuda: Lazer e Praias', 'Litoral agitado, com o famoso complexo Axé Moi. Inclui as praias de Arraial d\'Ajuda e Caraíva, com forte vida noturna e lazer para jovens.' , 140.00, 'Águas e Calmaria', @id_porto_seguro),

-- Aventura e Adrenalina / Natureza
('Chapada Diamantina: Aventura e Cavernas (Lençóis)', 'Polo do ecoturismo, com foco em trilhas, cachoeiras (Fumaça), grutas (Pratinha, Lapa Doce) e paisagens inesquecíveis (Morro do Pai Inácio).' , 130.00, 'Aventura e Adrenalina', @id_lencois),
('Itacaré: Surf, Rafting e Litoral Aventura', 'Litoral sul focado em esportes de aventura como surf e rafting no Rio de Contas. Ambiente rústico-chique com trilhas para praias selvagens.' , 150.00, 'Aventura e Adrenalina', @id_itacare),
('Morro de São Paulo: Praias e Adrenalina (Cairu)', 'Ilha com acesso limitado, famosa por suas praias e a Tirolesa de 350m que termina na Primeira Praia, ideal para aventura e vida noturna.' , 180.00, 'Águas e Calmaria', @id_cairu),

-- Roteiro Personalizado/Temático
('Praia do Forte: Resorts e Natureza (Mata de São João)', 'Destino de alto padrão, famoso pelos resorts de luxo e pelo Projeto Tamar (conservação de tartarugas marinhas), com foco em lazer familiar e natureza.' , 250.00, 'Roteiro Personalizado', @id_mata_sao_joao),
('Ilhéus: Cacau, História e Litoral Sul', 'Antiga capital do Cacau (ligada a Jorge Amado). Foco em história, arquitetura colonial, praias e turismo gastronômico (fazendas de cacau e chocolate).' , 110.00, 'Roteiro Personalizado', @id_ilheus);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_salvador = (SELECT id FROM destinos WHERE nome = 'Salvador: Cultura, Lazer Urbano e Carnaval');
SET @dest_porto_seguro = (SELECT id FROM destinos WHERE nome = 'Porto Seguro/Arraial d\'Ajuda: Lazer e Praias');
SET @dest_lencois = (SELECT id FROM destinos WHERE nome = 'Chapada Diamantina: Aventura e Cavernas (Lençóis)');
SET @dest_itacare = (SELECT id FROM destinos WHERE nome = 'Itacaré: Surf, Rafting e Litoral Aventura');
SET @dest_cairu = (SELECT id FROM destinos WHERE nome = 'Morro de São Paulo: Praias e Adrenalina (Cairu)');
SET @dest_mata_sao_joao = (SELECT id FROM destinos WHERE nome = 'Praia do Forte: Resorts e Natureza (Mata de São João)');
SET @dest_ilheus = (SELECT id FROM destinos WHERE nome = 'Ilhéus: Cacau, História e Litoral Sul');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Salvador
(@dest_salvador, @tag_lazer_urbano),
(@dest_salvador, @tag_gastronomia),
(@dest_salvador, @tag_arquitetura_antiga),
(@dest_salvador, @tag_eventos),
(@dest_salvador, @tag_compras),

-- Porto Seguro/Arraial d'Ajuda
(@dest_porto_seguro, @tag_lazer_urbano),
(@dest_porto_seguro, @tag_criancas),
(@dest_porto_seguro, @tag_festivais),

-- Lençóis (Chapada Diamantina)
(@dest_lencois, @tag_aventura_natureza),
(@dest_lencois, @tag_lugares_unicos),

-- Itacaré
(@dest_itacare, @tag_aventura_natureza),
(@dest_itacare, @tag_lugares_unicos),
(@dest_itacare, @tag_gastronomia),

-- Morro de São Paulo (Cairu)
(@dest_cairu, @tag_aventura_natureza),
(@dest_cairu, @tag_lugares_unicos),
(@dest_cairu, @tag_festivais),

-- Praia do Forte (Mata de São João)
(@dest_mata_sao_joao, @tag_criancas),
(@dest_mata_sao_joao, @tag_lugares_unicos),
(@dest_mata_sao_joao, @tag_gastronomia),

-- Ilhéus
(@dest_ilheus, @tag_arquitetura_antiga),
(@dest_ilheus, @tag_gastronomia)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ############################## FIM BAHIA ##############################
-- #######################################################################

-- #######################################################################
-- ##################### ESTADO: RIO GRANDE DO NORTE (RN) ####################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Rio Grande do Norte', 'RN')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_rn = (SELECT id FROM estados WHERE uf = 'RN');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_rn).
INSERT INTO cidades (nome, id_estado) VALUES
('Natal', @id_rn),
('Tibau do Sul', @id_rn), -- Foco: Praia de Pipa (distrito)
('Mossoró', @id_rn),
('Galinhos', @id_rn),
('Maxaranguape', @id_rn), -- Foco: Maracajaú (parques aquáticos)
('Apodi', @id_rn)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_natal = (SELECT id FROM cidades WHERE nome = 'Natal');
SET @id_tibau_do_sul = (SELECT id FROM cidades WHERE nome = 'Tibau do Sul');
SET @id_mossoro = (SELECT id FROM cidades WHERE nome = 'Mossoró');
SET @id_galinhos = (SELECT id FROM cidades WHERE nome = 'Galinhos');
SET @id_maxaranguape = (SELECT id FROM cidades WHERE nome = 'Maxaranguape');
SET @id_apodi = (SELECT id FROM cidades WHERE nome = 'Apodi');


-- 3. INSERÇÃO DE TAGS (Reutilizando as tags já criadas ou inserindo novas, se necessário)
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Litoral/Sertão)'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos'),
('Eventos de Grande Porte')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Sertão)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_eventos = (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte');
SET @tag_parques_tematicos = (SELECT id FROM tags WHERE nome = 'Parques Temáticos Famosos');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Eventos
('Natal: Lazer Urbano, Dunas e Forte Histórico', 'Capital do RN com lazer urbano completo, vida noturna, Shoppings e gastronomia. Famosa pelo Forte dos Reis Magos (história) e passeios de buggy pelas dunas de Genipabu.' , 150.00, 'Passeios e Lazer', @id_natal),
('Mossoró: Eventos de Grande Porte e Lazer Regional', 'Segundo maior polo urbano do estado, conhecido pelos grandes eventos (Mossoró Cidade Junina e Auto da Liberdade) e pela boa infraestrutura de lazer (shoppings e bares).' , 110.00, 'Passeios e Lazer', @id_mossoro),

-- Aventura e Adrenalina / Natureza
('Praia da Pipa: Falésias, Kitesurf e Vida Noturna', 'Um dos balneários mais famosos, com falésias coloridas, observação de golfinhos, vida noturna agitada e praias ideais para surf e kitesurf. O foco é em aventura e natureza vibrante.' , 180.00, 'Aventura e Adrenalina', @id_tibau_do_sul),
('Galinhos: Natureza Intacta, Dunas e Kitesurf', 'Península isolada, com acesso limitado (sem pontes), ideal para quem busca dunas, salinas, aventura em mar aberto (kitesurf) e uma experiência de natureza rústica e intocada.' , 130.00, 'Aventura e Adrenalina', @id_galinhos),
('Maracajaú: Mergulho e Parques Aquáticos Naturais', 'Conhecida como o Caribe brasileiro, famosa pelas piscinas naturais (parrachos), onde se pratica mergulho e snorkel. Oferece complexos de lazer aquático com foco em famílias e crianças.' , 160.00, 'Águas e Calmaria', @id_maxaranguape),

-- Roteiro Personalizado/Temático
('Apodi: Sítio Arqueológico e História Antiga', 'Destino menos conhecido, mas único. Abriga o Lajedo de Soledade, um sítio arqueológico com cavernas e pinturas rupestres que oferece uma aventura histórica e geológica única no sertão.' , 90.00, 'Roteiro Personalizado', @id_apodi);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_natal = (SELECT id FROM destinos WHERE nome = 'Natal: Lazer Urbano, Dunas e Forte Histórico');
SET @dest_mossoro = (SELECT id FROM destinos WHERE nome = 'Mossoró: Eventos de Grande Porte e Lazer Regional');
SET @dest_pipa = (SELECT id FROM destinos WHERE nome = 'Praia da Pipa: Falésias, Kitesurf e Vida Noturna');
SET @dest_galinhos = (SELECT id FROM destinos WHERE nome = 'Galinhos: Natureza Intacta, Dunas e Kitesurf');
SET @dest_maracajau = (SELECT id FROM destinos WHERE nome = 'Maracajaú: Mergulho e Parques Aquáticos Naturais');
SET @dest_apodi = (SELECT id FROM destinos WHERE nome = 'Apodi: Sítio Arqueológico e História Antiga');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Natal
(@dest_natal, @tag_lazer_urbano),
(@dest_natal, @tag_arquitetura_antiga),
(@dest_natal, @tag_eventos),
(@dest_natal, @tag_aventura_natureza),

-- Mossoró
(@dest_mossoro, @tag_eventos),
(@dest_mossoro, @tag_lazer_urbano),
(@dest_mossoro, @tag_criancas),
(@dest_mossoro, @tag_gastronomia),

-- Praia da Pipa
(@dest_pipa, @tag_aventura_natureza),
(@dest_pipa, @tag_lugares_unicos),
(@dest_pipa, @tag_gastronomia),

-- Galinhos
(@dest_galinhos, @tag_aventura_natureza),
(@dest_galinhos, @tag_lugares_unicos),

-- Maracajaú
(@dest_maracajau, @tag_criancas),
(@dest_maracajau, @tag_lugares_unicos),
(@dest_maracajau, @tag_aventura_natureza),
(@dest_maracajau, @tag_parques_tematicos),

-- Apodi
(@dest_apodi, @tag_lugares_unicos),
(@dest_apodi, @tag_arquitetura_antiga)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ##################### FIM RIO GRANDE DO NORTE #########################
-- #######################################################################

-- #######################################################################
-- ############################# ESTADO: CEARÁ (CE) ############################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Ceará', 'CE')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_ce = (SELECT id FROM estados WHERE uf = 'CE');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_ce).
INSERT INTO cidades (nome, id_estado) VALUES
('Fortaleza', @id_ce),
('Aquiraz', @id_ce),
('Jijoca de Jericoacoara', @id_ce),
('Juazeiro do Norte', @id_ce),
('Aracati', @id_ce), -- Foco: Canoa Quebrada (distrito)
('Crato', @id_ce),
('Guaramiranga', @id_ce)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_fortaleza = (SELECT id FROM cidades WHERE nome = 'Fortaleza');
SET @id_aquiraz = (SELECT id FROM cidades WHERE nome = 'Aquiraz');
SET @id_jijoca = (SELECT id FROM cidades WHERE nome = 'Jijoca de Jericoacoara');
SET @id_juazeiro = (SELECT id FROM cidades WHERE nome = 'Juazeiro do Norte');
SET @id_aracati = (SELECT id FROM cidades WHERE nome = 'Aracati');
SET @id_crato = (SELECT id FROM cidades WHERE nome = 'Crato');
SET @id_guaramiranga = (SELECT id FROM cidades WHERE nome = 'Guaramiranga');


-- 3. INSERÇÃO DE TAGS (Reutilizando as tags já criadas ou inserindo novas, se necessário)
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Litoral/Serra)'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos'),
('Eventos de Grande Porte')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Serra)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_parques_tematicos = (SELECT id FROM tags WHERE nome = 'Parques Temáticos Famosos');
SET @tag_eventos = (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Eventos
('Fortaleza: Lazer Urbano, Gastronomia e Vida Noturna', 'Capital do Ceará, com forte lazer urbano (shoppings), vida noturna agitada (Praia de Iracema), gastronomia e eventos de grande porte. Possui o Mercado Central para compras.' , 140.00, 'Passeios e Lazer', @id_fortaleza),
('Aquiraz: Beach Park e Lazer Familiar (Acqua Park)', 'Sede do maior parque aquático da América Latina (Beach Park/Acqua Park), com foco em lazer familiar e infraestrutura para crianças. Oferece resorts de alto padrão.' , 220.00, 'Passeios e Lazer', @id_aquiraz),

-- Aventura e Adrenalina / Natureza
('Jericoacoara: Ecoturismo de Luxo, Aventura e Paisagens', 'Famoso polo de ecoturismo e aventura (kitesurf, windsurf), conhecido pela Duna do Pôr do Sol e Pedra Furada. Ambiente rústico-chique e de luxo, com foco em casais e aventureiros.' , 250.00, 'Aventura e Adrenalina', @id_jijoca),
('Canoa Quebrada: Falésias, Buggy e Arquitetura Antiga', 'Destino famoso pelas falésias coloridas, passeios de buggy e kitesurf. A cidade sede (Aracati) é tombada pelo IPHAN e oferece um rico centro histórico.' , 120.00, 'Aventura e Adrenalina', @id_aracati),
('Guaramiranga: Clima Serrano, Cachoeiras e Festivais', 'Destino de serra (Maciço de Baturité), com clima mais ameno, cachoeiras, trilhas e paisagens. É famosa por sediar importantes festivais de música e teatro (Festivais de Teatro e Música).' , 130.00, 'Aventura e Adrenalina', @id_guaramiranga),

-- Roteiro Personalizado/Temático
('Juazeiro do Norte: Turismo Religioso e Artesanato', 'Polo do Cariri, famoso pelo turismo de fé (Estátua do Padre Cícero, Romarias), centros de artesanato (Mestre Noza) e lazer urbano regional.' , 110.00, 'Roteiro Personalizado', @id_juazeiro),
('Crato: Paleontologia, Geopark e Cultura', 'Cidade vizinha a Juazeiro, conhecida pelo Museu de Paleontologia, que se integra ao Geopark Araripe (foco em geologia, museus e história pré-histórica).' , 90.00, 'Roteiro Personalizado', @id_crato);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_fortaleza = (SELECT id FROM destinos WHERE nome = 'Fortaleza: Lazer Urbano, Gastronomia e Vida Noturna');
SET @dest_aquiraz = (SELECT id FROM destinos WHERE nome = 'Aquiraz: Beach Park e Lazer Familiar (Acqua Park)');
SET @dest_jericoacoara = (SELECT id FROM destinos WHERE nome = 'Jericoacoara: Ecoturismo de Luxo, Aventura e Paisagens');
SET @dest_canoa_quebrada = (SELECT id FROM destinos WHERE nome = 'Canoa Quebrada: Falésias, Buggy e Arquitetura Antiga');
SET @dest_guaramiranga = (SELECT id FROM destinos WHERE nome = 'Guaramiranga: Clima Serrano, Cachoeiras e Festivais');
SET @dest_juazeiro = (SELECT id FROM destinos WHERE nome = 'Juazeiro do Norte: Turismo Religioso e Artesanato');
SET @dest_crato = (SELECT id FROM destinos WHERE nome = 'Crato: Paleontologia, Geopark e Cultura');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Fortaleza
(@dest_fortaleza, @tag_lazer_urbano),
(@dest_fortaleza, @tag_gastronomia),
(@dest_fortaleza, @tag_compras),
(@dest_fortaleza, @tag_eventos),

-- Aquiraz
(@dest_aquiraz, @tag_criancas),
(@dest_aquiraz, @tag_parques_tematicos),
(@dest_aquiraz, @tag_aventura_natureza),

-- Jericoacoara
(@dest_jericoacoara, @tag_aventura_natureza),
(@dest_jericoacoara, @tag_lugares_unicos),
(@dest_jericoacoara, @tag_gastronomia),

-- Canoa Quebrada
(@dest_canoa_quebrada, @tag_aventura_natureza),
(@dest_canoa_quebrada, @tag_lugares_unicos),
(@dest_canoa_quebrada, @tag_arquitetura_antiga),

-- Guaramiranga
(@dest_guaramiranga, @tag_festivais),
(@dest_guaramiranga, @tag_aventura_natureza),

-- Juazeiro do Norte
(@dest_juazeiro, @tag_eventos),
(@dest_juazeiro, @tag_compras),
(@dest_juazeiro, @tag_arquitetura_antiga),

-- Crato
(@dest_crato, @tag_lugares_unicos),
(@dest_crato, @tag_arquitetura_antiga)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ############################## FIM CEARÁ ##############################
-- #######################################################################
-- #######################################################################
-- ########################### ESTADO: ACRE (AC) ###########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Acre', 'AC')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_ac = (SELECT id FROM estados WHERE uf = 'AC');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_ac).
INSERT INTO cidades (nome, id_estado) VALUES
('Rio Branco', @id_ac),
('Cruzeiro do Sul', @id_ac),
('Brasiléia', @id_ac),
('Sena Madureira', @id_ac),
('Assis Brasil', @id_ac),
('Plácido de Castro', @id_ac)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_rio_branco = (SELECT id FROM cidades WHERE nome = 'Rio Branco');
SET @id_cruzeiro_do_sul = (SELECT id FROM cidades WHERE nome = 'Cruzeiro do Sul');
SET @id_brasileia = (SELECT id FROM cidades WHERE nome = 'Brasiléia');
SET @id_sena_madureira = (SELECT id FROM cidades WHERE nome = 'Sena Madureira');
SET @id_assis_brasil = (SELECT id FROM cidades WHERE nome = 'Assis Brasil');
SET @id_placido_de_castro = (SELECT id FROM cidades WHERE nome = 'Plácido de Castro');


-- 3. INSERÇÃO DE TAGS (Reutilizando as tags já criadas ou inserindo novas, se necessário)
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Litoral/Serra)'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos'),
('Eventos de Grande Porte')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Serra)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_eventos = (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Eventos
('Rio Branco: Lazer Urbano, Cultura e Polo de Eventos', 'Única cidade com infraestrutura completa de lazer urbano, shoppings, cinemas e boliche. Forte polo de eventos estaduais (Expoacre) e centro de serviços.' , 150.00, 'Passeios e Lazer', @id_rio_branco),
('Sena Madureira: Turismo Gastronômico e Rota do Amendoim', 'Conhecida como o "Point do Amendoim" do Acre. O turismo se concentra na produção e venda de derivados do amendoim e outros produtos agrícolas regionais.' , 80.00, 'Experiências Gastronômicas', @id_sena_madureira),

-- Aventura e Adrenalina / Natureza
('Cruzeiro do Sul: Ecoturismo de Aventura, Rios e Cultura Indígena', 'Segundo maior polo econômico. Porta de entrada para o Parque Nacional da Serra do Divisor, com trilhas, cachoeiras e rios (ecoturismo de aventura). Cultura indígena e feiras regionais.' , 120.00, 'Aventura e Adrenalina', @id_cruzeiro_do_sul),
('Assis Brasil: Tríplice Fronteira e Natureza Intacta', 'Cidade na Tríplice Fronteira (Brasil-Peru-Bolívia), conhecida pelo comércio e como porta de entrada para o ecoturismo na floresta amazônica.' , 100.00, 'Aventura e Adrenalina', @id_assis_brasil),
('Plácido de Castro: Ecoturismo de Rio e Natureza (Rio Abunã)', 'Famosa pela bacia do Rio Abunã, oferece ecoturismo de rio, pesca esportiva e áreas de lazer ao ar livre, além de sediar eventos regionais.' , 110.00, 'Águas e Calmaria', @id_placido_de_castro),

-- Roteiro Personalizado/Temático
('Brasiléia/Epitaciolândia: Fronteira, Comércio e Cultura Binacional', 'Foco principal é o turismo de compras e a experiência de fronteira com Cobija (Bolívia), oferecendo intercâmbio cultural e arquitetura marcada por essa dinâmica.' , 90.00, 'Roteiro Personalizado', @id_brasileia);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_rio_branco = (SELECT id FROM destinos WHERE nome = 'Rio Branco: Lazer Urbano, Cultura e Polo de Eventos');
SET @dest_sena_madureira = (SELECT id FROM destinos WHERE nome = 'Sena Madureira: Turismo Gastronômico e Rota do Amendoim');
SET @dest_cruzeiro_do_sul = (SELECT id FROM destinos WHERE nome = 'Cruzeiro do Sul: Ecoturismo de Aventura, Rios e Cultura Indígena');
SET @dest_assis_brasil = (SELECT id FROM destinos WHERE nome = 'Assis Brasil: Tríplice Fronteira e Natureza Intacta');
SET @dest_placido_de_castro = (SELECT id FROM destinos WHERE nome = 'Plácido de Castro: Ecoturismo de Rio e Natureza (Rio Abunã)');
SET @dest_brasileia = (SELECT id FROM destinos WHERE nome = 'Brasiléia/Epitaciolândia: Fronteira, Comércio e Cultura Binacional');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Rio Branco
(@dest_rio_branco, @tag_lazer_urbano),
(@dest_rio_branco, @tag_compras),
(@dest_rio_branco, @tag_eventos),
(@dest_rio_branco, @tag_criancas),
(@dest_rio_branco, @tag_gastronomia),

-- Sena Madureira
(@dest_sena_madureira, @tag_gastronomia),
(@dest_sena_madureira, @tag_festivais),

-- Cruzeiro do Sul
(@dest_cruzeiro_do_sul, @tag_aventura_natureza),
(@dest_cruzeiro_do_sul, @tag_lugares_unicos),
(@dest_cruzeiro_do_sul, @tag_festivais),

-- Assis Brasil
(@dest_assis_brasil, @tag_aventura_natureza),
(@dest_assis_brasil, @tag_lugares_unicos),
(@dest_assis_brasil, @tag_compras),

-- Plácido de Castro
(@dest_placido_de_castro, @tag_aventura_natureza),
(@dest_placido_de_castro, @tag_lugares_unicos),
(@dest_placido_de_castro, @tag_criancas),

-- Brasiléia/Epitaciolândia
(@dest_brasileia, @tag_compras),
(@dest_brasileia, @tag_lugares_unicos),
(@dest_brasileia, @tag_arquitetura_antiga)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ############################## FIM ACRE ###############################
-- #######################################################################
-- #######################################################################
-- ############################ ESTADO: SERGIPE (SE) ###########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Sergipe', 'SE')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- Armazena o ID do estado em uma variável
SET @id_se = (SELECT id FROM estados WHERE uf = 'SE');

-- 2. INSERÇÃO DE CIDADES
-- Garante que as cidades sejam inseridas e associa ao ID do estado (@id_se).
INSERT INTO cidades (nome, id_estado) VALUES
('Aracaju', @id_se),
('Canindé de São Francisco', @id_se),
('São Cristóvão', @id_se),
('Poço Redondo', @id_se),
('Estância', @id_se), -- Foco: Crôa do Goré / Ilha dos Namorados (Povoado de Mosqueiro)
('Nossa Senhora do Socorro', @id_se)
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE IDs DE CIDADES (Para uso na tabela 'destinos')
SET @id_aracaju = (SELECT id FROM cidades WHERE nome = 'Aracaju');
SET @id_caninde = (SELECT id FROM cidades WHERE nome = 'Canindé de São Francisco');
SET @id_sao_cristovao = (SELECT id FROM cidades WHERE nome = 'São Cristóvão');
SET @id_poco_redondo = (SELECT id FROM cidades WHERE nome = 'Poço Redondo');
SET @id_estancia = (SELECT id FROM cidades WHERE nome = 'Estância');
SET @id_nossa_sra_socorro = (SELECT id FROM cidades WHERE nome = 'Nossa Senhora do Socorro');


-- 3. INSERÇÃO DE TAGS (Reutilizando as tags já criadas ou inserindo novas, se necessário)
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Experiências Gastronômicas'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Litoral/Serra)'),
('Lugares Únicos (Natureza/Geologia)'),
('Infraestrutura para Crianças'),
('Turismo de Compras'),
('Festivais de Teatro e Música'),
('Parques Temáticos Famosos'),
('Eventos de Grande Porte')
ON DUPLICATE KEY UPDATE nome = nome;

-- SETS DE ID DE TAGS (Para uso na tabela 'destino_tags')
SET @tag_lazer_urbano = (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo');
SET @tag_gastronomia = (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas');
SET @tag_arquitetura_antiga = (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica');
SET @tag_aventura_natureza = (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Serra)');
SET @tag_lugares_unicos = (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)');
SET @tag_criancas = (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças');
SET @tag_compras = (SELECT id FROM tags WHERE nome = 'Turismo de Compras');
SET @tag_festivais = (SELECT id FROM tags WHERE nome = 'Festivais de Teatro e Música');
SET @tag_parques_tematicos = (SELECT id FROM tags WHERE nome = 'Parques Temáticos Famosos');
SET @tag_eventos = (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte');


-- 4. INSERÇÃO DE DESTINOS
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Passeios e Lazer / Eventos
('Aracaju: Lazer Urbano, Eventos e Museus Interativos', 'Capital com a única oferta completa de lazer urbano (Shoppings, Boliche, Cinemas). Possui o Museu da Gente Sergipana (Museu Interativo/Tecnológico) e sedia os maiores eventos.' , 140.00, 'Passeios e Lazer', @id_aracaju),
('Nossa Senhora do Socorro: Compras e Lazer Urbano Regional', 'Município da Grande Aracaju que centraliza o lazer para parte da região. Abriga um Shopping Center (Shopping Prêmio) com cinemas, praça de alimentação e lazer indoor.' , 80.00, 'Passeios e Lazer', @id_nossa_sra_socorro),

-- Aventura e Adrenalina / Natureza
('Cânion do Xingó (Canindé de São Francisco): Ecoturismo de Aventura', 'Porta de entrada para o Cânion do Xingó (Rio São Francisco), com ecoturismo de aventura (passeios de catamarã) e paisagens únicas. É a fronteira com Piranhas (AL) e Pão de Açúcar (AL).' , 180.00, 'Aventura e Adrenalina', @id_caninde),
('Poço Redondo: Rota do Cangaço e Aventuras na Caatinga', 'Ponto de partida para a Rota do Cangaço, incluindo a Grota do Angico (onde Lampião e Maria Bonita morreram). O passeio de barco/catamarã envolve trilhas na caatinga, sendo uma aventura inesquecível e histórica.' , 110.00, 'Aventura e Adrenalina', @id_poco_redondo),
('Estância: Crôa do Goré, Ilha dos Namorados e Aventura Aquática', 'Foco em lazer aquático no Litoral Sul. Abriga a Praia do Saco e é o ponto de partida para a Crôa do Goré (banco de areia que some com a maré) e a Ilha dos Namorados (lazer com estrutura).' , 130.00, 'Águas e Calmaria', @id_estancia),

-- Roteiro Personalizado/Temático
('São Cristóvão: Arquitetura Histórica e Patrimônio da Humanidade', 'Quarta cidade mais antiga do Brasil e a antiga capital de Sergipe. Seu centro histórico é tombado pela UNESCO (Praça São Francisco).' , 90.00, 'Roteiro Personalizado', @id_sao_cristovao);


-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags)

-- Variáveis auxiliares para os IDs dos Destinos
SET @dest_aracaju = (SELECT id FROM destinos WHERE nome = 'Aracaju: Lazer Urbano, Eventos e Museus Interativos');
SET @dest_nossa_sra_socorro = (SELECT id FROM destinos WHERE nome = 'Nossa Senhora do Socorro: Compras e Lazer Urbano Regional');
SET @dest_caninde = (SELECT id FROM destinos WHERE nome = 'Cânion do Xingó (Canindé de São Francisco): Ecoturismo de Aventura');
SET @dest_poco_redondo = (SELECT id FROM destinos WHERE nome = 'Poço Redondo: Rota do Cangaço e Aventuras na Caatinga');
SET @dest_estancia = (SELECT id FROM destinos WHERE nome = 'Estância: Crôa do Goré, Ilha dos Namorados e Aventura Aquática');
SET @dest_sao_cristovao = (SELECT id FROM destinos WHERE nome = 'São Cristóvão: Arquitetura Histórica e Patrimônio da Humanidade');


INSERT INTO destino_tags (id_destino, id_tag) VALUES
-- Aracaju
(@dest_aracaju, @tag_lazer_urbano),
(@dest_aracaju, @tag_gastronomia),
(@dest_aracaju, @tag_compras),
(@dest_aracaju, @tag_eventos),
(@dest_aracaju, @tag_criancas),
(@dest_aracaju, @tag_lugares_unicos), -- Pelo museu interativo

-- Nossa Senhora do Socorro
(@dest_nossa_sra_socorro, @tag_compras),
(@dest_nossa_sra_socorro, @tag_lazer_urbano),
(@dest_nossa_sra_socorro, @tag_criancas),

-- Canindé de São Francisco
(@dest_caninde, @tag_aventura_natureza),
(@dest_caninde, @tag_lugares_unicos),

-- Poço Redondo
(@dest_poco_redondo, @tag_aventura_natureza),
(@dest_poco_redondo, @tag_lugares_unicos),
(@dest_poco_redondo, @tag_arquitetura_antiga),

-- Estância
(@dest_estancia, @tag_lugares_unicos),
(@dest_estancia, @tag_aventura_natureza),
(@dest_estancia, @tag_criancas),

-- São Cristóvão
(@dest_sao_cristovao, @tag_arquitetura_antiga),
(@dest_sao_cristovao, @tag_lugares_unicos)
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ############################### FIM SERGIPE ###############################
-- #######################################################################

-- #######################################################################
-- ######################### UNIDADE FEDERATIVA: RORAIMA (RR) ########################
-- #######################################################################

-- 1. INSERÇÃO DO ESTADO NA TABELA 'estados'
INSERT INTO estados (nome, uf) VALUES ('Roraima', 'RR')
ON DUPLICATE KEY UPDATE nome = VALUES(nome);

-- 2. INSERÇÃO DE CIDADES (Usando sub-select para obter o ID do estado)
INSERT INTO cidades (nome, id_estado) VALUES
('Boa Vista', (SELECT id FROM estados WHERE uf = 'RR')),
('Pacaraima', (SELECT id FROM estados WHERE uf = 'RR')),
('Bonfim', (SELECT id FROM estados WHERE uf = 'RR')),
('Caracaraí', (SELECT id FROM estados WHERE uf = 'RR')),
('Amajari', (SELECT id FROM estados WHERE uf = 'RR'))
ON DUPLICATE KEY UPDATE nome = nome;

-- 3. INSERÇÃO DE TAGS (Garantindo que as tags utilizadas existam)
INSERT INTO tags (nome) VALUES
('Lazer Urbano Completo'),
('Turismo de Compras'),
('Infraestrutura para Crianças'),
('Eventos de Grande Porte'),
('Arquitetura Antiga e Histórica'),
('Aventura em Natureza (Litoral/Serra)'),
('Lugares Únicos (Natureza/Geologia)'),
('Experiências Gastronômicas')
ON DUPLICATE KEY UPDATE nome = nome;

-- 4. INSERÇÃO DE DESTINOS (Usando sub-select para obter o ID da cidade)
INSERT INTO destinos (nome, descricao, preco_diaria, filtro_recomendacao, id_cidade) VALUES
-- Lazer Urbano / Eventos
('Boa Vista: Lazer Urbano Completo, Compras e Eventos', 'Capital com infraestrutura urbana completa: Shopping (Cinema, Boliche), Complexo Ayrton Senna (parques, lazer), Selvinha Amazônica (temática p/ crianças), eventos e comércio.', 200.00, 'Passeios e Lazer', (SELECT id FROM cidades WHERE nome = 'Boa Vista')),
('Pacaraima: Comércio e Cultura de Fronteira com a Venezuela', 'Polo de compras fronteiriço. O principal atrativo é o fluxo comercial e a possibilidade de compras em Santa Elena de Uairén (cidade venezuelana vizinha).', 80.00, 'Turismo de Compras', (SELECT id FROM cidades WHERE nome = 'Pacaraima')),
('Bonfim: Cultura, Eventos e Fronteira com a Guiana', 'Polo cultural e logístico de fronteira com a Guiana (via ponte sobre o Rio Tacutu). Possui feiras e arquitetura local.', 90.00, 'Roteiro Personalizado', (SELECT id FROM cidades WHERE nome = 'Bonfim')),

-- Aventura e Ecoturismo
('Caracaraí e Rorainópolis: Pesca Esportiva e Ecoturismo de Selva', 'Forte no turismo de Pesca Esportiva no Baixo Rio Branco, com hotéis de selva especializados e acesso ao Parque Nacional do Viruá (Caracaraí). Destaque para a culinária de peixes amazônicos.', 180.00, 'Aventura e Adrenalina', (SELECT id FROM cidades WHERE nome = 'Caracaraí')),
('Amajari / Serra do Tepequém: Ecoturismo, Cachoeiras e Garimpo Histórico', 'Famosa pela Serra do Tepequém, área de garimpo desativada, transformada em polo de ecoturismo com inúmeras cachoeiras (Cachoeira do Paiva, Barata, Fundo) e o Poço Esmeralda.', 130.00, 'Aventura e Adrenalina', (SELECT id FROM cidades WHERE nome = 'Amajari'))
ON DUPLICATE KEY UPDATE nome = nome;

-- 5. INSERT DESTINO_TAGS (Relacionamento entre Destinos e Tags - Usando sub-select para obter os IDs)
INSERT INTO destino_tags (id_destino, id_tag) VALUES

-- Boa Vista
((SELECT id FROM destinos WHERE nome = 'Boa Vista: Lazer Urbano Completo, Compras e Eventos'), (SELECT id FROM tags WHERE nome = 'Lazer Urbano Completo')),
((SELECT id FROM destinos WHERE nome = 'Boa Vista: Lazer Urbano Completo, Compras e Eventos'), (SELECT id FROM tags WHERE nome = 'Turismo de Compras')),
((SELECT id FROM destinos WHERE nome = 'Boa Vista: Lazer Urbano Completo, Compras e Eventos'), (SELECT id FROM tags WHERE nome = 'Infraestrutura para Crianças')),
((SELECT id FROM destinos WHERE nome = 'Boa Vista: Lazer Urbano Completo, Compras e Eventos'), (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte')),

-- Pacaraima
((SELECT id FROM destinos WHERE nome = 'Pacaraima: Comércio e Cultura de Fronteira com a Venezuela'), (SELECT id FROM tags WHERE nome = 'Turismo de Compras')),
((SELECT id FROM destinos WHERE nome = 'Pacaraima: Comércio e Cultura de Fronteira com a Venezuela'), (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)')),

-- Bonfim
((SELECT id FROM destinos WHERE nome = 'Bonfim: Cultura, Eventos e Fronteira com a Guiana'), (SELECT id FROM tags WHERE nome = 'Arquitetura Antiga e Histórica')),
((SELECT id FROM destinos WHERE nome = 'Bonfim: Cultura, Eventos e Fronteira com a Guiana'), (SELECT id FROM tags WHERE nome = 'Eventos de Grande Porte')),
((SELECT id FROM destinos WHERE nome = 'Bonfim: Cultura, Eventos e Fronteira com a Guiana'), (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas')),

-- Caracaraí e Rorainópolis
((SELECT id FROM destinos WHERE nome = 'Caracaraí e Rorainópolis: Pesca Esportiva e Ecoturismo de Selva'), (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Serra)')),
((SELECT id FROM destinos WHERE nome = 'Caracaraí e Rorainópolis: Pesca Esportiva e Ecoturismo de Selva'), (SELECT id FROM tags WHERE nome = 'Experiências Gastronômicas')),

-- Amajari / Serra do Tepequém
((SELECT id FROM destinos WHERE nome = 'Amajari / Serra do Tepequém: Ecoturismo, Cachoeiras e Garimpo Histórico'), (SELECT id FROM tags WHERE nome = 'Aventura em Natureza (Litoral/Serra)')),
((SELECT id FROM destinos WHERE nome = 'Amajari / Serra do Tepequém: Ecoturismo, Cachoeiras e Garimpo Histórico'), (SELECT id FROM tags WHERE nome = 'Lugares Únicos (Natureza/Geologia)'))
ON DUPLICATE KEY UPDATE id_destino = id_destino;

-- #######################################################################
-- ########################### FIM RORAIMA (ROBUSTO) ###########################
-- #######################################################################

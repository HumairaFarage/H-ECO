-- H-ECO · Grupo VIII · g08 · base de dados final: criação e dados de teste
drop database if exists heco;

create database heco character set utf8mb4 collate utf8mb4_unicode_ci;

use heco;

create table distritos (
    id int auto_increment primary key,
    nome longtext not null
);

create table municipios (
    id int auto_increment primary key,
    distrito_id int not null,
    nome longtext not null,
    limite multipolygon not null srid 4326,
    criado_em timestamp default current_timestamp,
    atualizado_em timestamp default current_timestamp on update current_timestamp,
    foreign key (distrito_id) references distritos (id)
);

create table contentores (
    id int auto_increment primary key,
    municipio_id int not null,
    codigo varchar(20) unique,
    tipo longtext,
    estado_atual enum('vazio', 'médio', 'cheio') not null default 'vazio',
    latitude double not null,
    longitude double not null,
    verificado boolean not null default true,
    criado_em timestamp default current_timestamp,
    atualizado_em timestamp default current_timestamp on update current_timestamp,
    foreign key (municipio_id) references municipios (id)
);

create table utilizadores (
    id int auto_increment primary key,
    municipio_id int,
    nome longtext not null,
    email longtext not null,
    hash_palavra_passe longtext,
    tipo enum(
        'administrador',
        'gestor municipal',
        'operador',
        'cidadão'
    ) not null,
    ativo boolean not null default true,
    criado_em timestamp default current_timestamp,
    atualizado_em timestamp default current_timestamp on update current_timestamp,
    foreign key (municipio_id) references municipios (id)
);

create table historico_contentores (
    id int auto_increment primary key,
    contentor_id int not null,
    estado enum('vazio', 'médio', 'cheio') not null,
    criado_em timestamp default current_timestamp,
    foreign key (contentor_id) references contentores (id)
);

create table ocorrencias (
    id int auto_increment primary key,
    utilizador_id int not null,
    contentor_id int not null,
    estado_reportado enum('vazio', 'médio', 'cheio') not null,
    prioridade enum('média', 'alta'),
    descricao longtext,
    chave_armazenamento longtext not null,
    latitude_reporte double,
    longitude_reporte double,
    distancia_m double,
    foto_capturada_em timestamp null,
    estado_validacao enum('pendente', 'rejeitada', 'aprovada') default 'pendente',
    validada_em timestamp null,
    criado_em timestamp default current_timestamp,
    foreign key (utilizador_id) references utilizadores (id),
    foreign key (contentor_id) references contentores (id)
);

create table notificacoes (
    id int auto_increment primary key,
    contentor_id int not null,
    utilizador_id int,
    mensagem longtext not null,
    entregue_em timestamp null,
    criado_em timestamp default current_timestamp,
    foreign key (contentor_id) references contentores (id),
    foreign key (utilizador_id) references utilizadores (id)
);

create table dispositivos (
    id int auto_increment primary key,
    utilizador_id int not null,
    token varchar(255) not null unique,
    plataforma varchar(20),
    criado_em timestamp default current_timestamp,
    foreign key (utilizador_id) references utilizadores (id)
);



insert into distritos (id, nome) values (1, 'Lisboa');

insert into municipios (id, distrito_id, nome, limite) values
    (1, 1, 'Moscavide', st_geomfromtext('multipolygon(((
        -9.105162 38.775025, -9.099425 38.775168, -9.0996207855 38.7830226965,
        -9.1053577855 38.7828796965, -9.105162 38.775025)))', 4326, 'axis-order=long-lat')),
    (2, 1, 'Lisboa (zona de demonstração)', st_geomfromtext('multipolygon(((
        -9.2300 38.6900, -9.0900 38.6900, -9.0900 38.8000, -9.2300 38.8000, -9.2300 38.6900)))', 4326, 'axis-order=long-lat'));

insert into contentores (id, codigo, municipio_id, tipo, estado_atual, latitude, longitude, verificado) values
    (1, 'HECO-0001', 1, 'Indiferenciado', 'vazio', 38.778000, -9.102000, true),
    (2, 'HECO-0002', 1, 'Papel e Cartão', 'vazio', 38.780000, -9.103000, true),
    (3, 'HECO-0003', 1, 'Embalagens', 'vazio', 38.782000, -9.101000, true);

insert into utilizadores (id, municipio_id, nome, email, hash_palavra_passe, tipo) values
    (1, 1, 'Humayra Farage', 'humayra@heco.pt', '8a1007895707e49b3e0b2a93b37441c1:84f7ef960c0f68a4e9beab1dce576a94a29e23973f4500b56564c1690eaba03995efa7f7c5fcf19ba7b0210cc2c233a26ed2f09fca50c7b7e0046682768d8c34', 'operador'),
    (2, 1, 'Margarida Sumbo', 'margarida@heco.pt', 'd8e532fa1e8fb7d7be27838e28bbe667:0b79bd5b0caf9b519198894ed806fe07d66fcb5947d70f4dfef786b8b9e5a12fcef9e35cdf2db7f671088755f5dc60e2992ff6a845ecdc61edc62b676778d0cd', 'gestor municipal'),
    (3, 1, 'Tiago João', 'tiago@heco.pt', '3a3ea82b255d574365a3aa02c900625b:bab8d259045dedaf93b1156ae9ec1b68dd3ea90808986d77ec72cbbead7b44da54775effe21bcc930d3f91c8d08d675ecb4dad5e29ed18a1f2e73588fb2cad9d', 'administrador'),
    (4, 1, 'Ana Silva', 'ana@heco.pt', 'd6b5cc3d3cbf1144a3aec12947625eee:580f2fd647f2a977fad95c470b748e8b127e8b61dcd2555715e2f1b4bfd0103ae37d0356854021667ac40a122c6fc9f2678ab2dce4f7f2a8ed8d55dae8bf1312', 'cidadão');

insert into historico_contentores (contentor_id, estado, criado_em) values
    (1, 'vazio', NOW() - INTERVAL 16800 MINUTE),
    (1, 'cheio', NOW() - INTERVAL 14520 MINUTE),
    (1, 'vazio', NOW() - INTERVAL 14340 MINUTE),
    (1, 'cheio', NOW() - INTERVAL 11700 MINUTE),
    (1, 'vazio', NOW() - INTERVAL 11400 MINUTE),
    (1, 'cheio', NOW() - INTERVAL 8940 MINUTE),
    (1, 'vazio', NOW() - INTERVAL 8700 MINUTE),
    (1, 'cheio', NOW() - INTERVAL 6540 MINUTE),
    (1, 'vazio', NOW() - INTERVAL 6180 MINUTE),
    (1, 'cheio', NOW() - INTERVAL 3360 MINUTE),
    (1, 'vazio', NOW() - INTERVAL 3180 MINUTE),
    (1, 'cheio', NOW() - INTERVAL 780 MINUTE),
    (1, 'vazio', NOW() - INTERVAL 540 MINUTE),
    (2, 'vazio', NOW() - INTERVAL 26160 MINUTE),
    (2, 'cheio', NOW() - INTERVAL 22440 MINUTE),
    (2, 'vazio', NOW() - INTERVAL 22080 MINUTE),
    (2, 'cheio', NOW() - INTERVAL 18600 MINUTE),
    (2, 'vazio', NOW() - INTERVAL 18360 MINUTE),
    (2, 'cheio', NOW() - INTERVAL 14160 MINUTE),
    (2, 'vazio', NOW() - INTERVAL 13680 MINUTE),
    (2, 'cheio', NOW() - INTERVAL 10380 MINUTE),
    (2, 'vazio', NOW() - INTERVAL 10080 MINUTE),
    (2, 'cheio', NOW() - INTERVAL 6120 MINUTE),
    (2, 'vazio', NOW() - INTERVAL 5700 MINUTE),
    (2, 'cheio', NOW() - INTERVAL 2100 MINUTE),
    (2, 'vazio', NOW() - INTERVAL 1800 MINUTE),
    (3, 'vazio', NOW() - INTERVAL 12300 MINUTE),
    (3, 'cheio', NOW() - INTERVAL 10500 MINUTE),
    (3, 'vazio', NOW() - INTERVAL 10380 MINUTE),
    (3, 'cheio', NOW() - INTERVAL 8760 MINUTE),
    (3, 'vazio', NOW() - INTERVAL 8580 MINUTE),
    (3, 'cheio', NOW() - INTERVAL 6600 MINUTE),
    (3, 'vazio', NOW() - INTERVAL 6480 MINUTE),
    (3, 'cheio', NOW() - INTERVAL 4740 MINUTE),
    (3, 'vazio', NOW() - INTERVAL 4500 MINUTE),
    (3, 'cheio', NOW() - INTERVAL 2400 MINUTE),
    (3, 'vazio', NOW() - INTERVAL 2220 MINUTE),
    (3, 'cheio', NOW() - INTERVAL 360 MINUTE),
    (3, 'vazio', NOW() - INTERVAL 240 MINUTE);

insert into ocorrencias (utilizador_id, contentor_id, estado_reportado, prioridade, descricao, chave_armazenamento, estado_validacao, criado_em) values
    (4, 1, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 800 MINUTE),
    (4, 1, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 3380 MINUTE),
    (4, 1, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 6560 MINUTE),
    (4, 1, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 8960 MINUTE),
    (4, 1, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 11720 MINUTE),
    (4, 1, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 14540 MINUTE),
    (4, 2, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 2120 MINUTE),
    (4, 2, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 6140 MINUTE),
    (4, 2, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 10400 MINUTE),
    (4, 2, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 14180 MINUTE),
    (4, 2, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 18620 MINUTE),
    (4, 2, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 22460 MINUTE),
    (4, 3, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 380 MINUTE),
    (4, 3, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 2420 MINUTE),
    (4, 3, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 4760 MINUTE),
    (4, 3, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 6620 MINUTE),
    (4, 3, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 8780 MINUTE),
    (4, 3, 'cheio', 'alta', NULL, 'teste-sem-foto', 'aprovada', NOW() - INTERVAL 10520 MINUTE);

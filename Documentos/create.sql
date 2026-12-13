-- H-ECO · Grupo VIII · g08 · criação da base de dados final (heco). Parte 1 de h_eco-moscavide.sql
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

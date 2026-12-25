-- Database per service : chaque microservice possède SA base.
-- (Ici une seule instance PostgreSQL pour économiser la RAM des postes,
--  mais aucun service n'accède à la base d'un autre.)
CREATE DATABASE catalog_db;
CREATE DATABASE order_db;
CREATE DATABASE inventory_db;

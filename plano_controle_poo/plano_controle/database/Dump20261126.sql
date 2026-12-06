CREATE DATABASE  IF NOT EXISTS `plano_controle` /*!40100 DEFAULT CHARACTER SET utf8mb3 */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `plano_controle`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: plano_controle
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `despesas`
--

DROP TABLE IF EXISTS `despesas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `despesas` (
  `id_despesa` int NOT NULL AUTO_INCREMENT,
  `data_despesa` date NOT NULL,
  `descricao` varchar(200) DEFAULT NULL,
  `valor_total` decimal(10,2) NOT NULL,
  `data_vencimento` date DEFAULT NULL,
  `status` varchar(45) DEFAULT NULL,
  `situacao_despesa` varchar(45) DEFAULT NULL,
  `observacao` varchar(205) DEFAULT NULL,
  `usuario_id` int NOT NULL,
  `categoria_despesa` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id_despesa`),
  KEY `usuario_id` (`usuario_id`),
  CONSTRAINT `despesas_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `usuario` (`idUsuário`)
) ENGINE=InnoDB AUTO_INCREMENT=116 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `despesas`
--

LOCK TABLES `despesas` WRITE;
/*!40000 ALTER TABLE `despesas` DISABLE KEYS */;
INSERT INTO `despesas` VALUES (1,'2026-10-03','Materia prima pra uso da Empresa',15000.00,'2026-11-03','Compra Registrada','Pagamento Realizado','Compra Teste',1,NULL),(2,'2026-10-04','Compra teste do pagamento parcial',15000.00,'2026-11-04','Compra Registrada','Pagamento Realizado','Compra teste pagamento parcial',1,NULL),(3,'2026-10-05','TESTE',100000.00,'2026-12-05','Compra Registrada','Pagamento Realizado','Teste',1,NULL),(101,'2026-11-03','Cimento e areia',850.00,'2026-11-05','Pago','Compra Registrada','Material para obra',1,'Material'),(102,'2026-11-03','Fios e tomadas',420.00,'2026-11-10','Pendente','Aguardando Pagamento','Material elétrico',1,'Material'),(103,'2026-11-04','Tintas e pincéis',1250.00,'2026-11-08','Parcial','Pagamento Parcial','Compra de tintas',1,'Material'),(104,'2026-11-04','Serviço terceirizado',900.00,'2026-11-04','Pago','Compra Registrada','Pagamento de Marcos Antônio',1,'Mão de obra'),(105,'2026-11-05','Frete de materiais',180.00,'2026-11-07','Pago','Compra Registrada','Transporte de materiais',1,'Transporte'),(106,'2026-11-05','Furadeira',680.00,'2026-11-15','Pendente','Aguardando Pagamento','Equipamento de trabalho',1,'Equipamento'),(107,'2026-11-06','Tijolos e argamassa',2300.00,'2026-11-12','Parcial','Pagamento Parcial','Material para reforma',1,'Material'),(108,'2026-11-06','Diária de serviço',250.00,'2026-11-06','Pago','Compra Registrada','Diária de Marcos Antônio',1,'Mão de obra'),(109,'2026-11-07','Materiais elétricos',760.00,'2026-11-14','Pendente','Aguardando Pagamento','Materiais para instalação',1,'Material'),(110,'2026-11-07','Transporte de ferramentas',150.00,'2026-11-07','Pago','Compra Registrada','Frete de ferramentas',1,'Transporte'),(111,'2026-11-08','Massa corrida e lixas',540.00,'2026-11-18','Pendente','Aguardando Pagamento','Material de acabamento',1,'Material'),(112,'2026-11-08','Equipamentos de proteção',390.00,'2026-11-20','Pendente','Aguardando Pagamento','EPIs para equipe',1,'Equipamento'),(113,'2026-10-08','teste',100.00,'2026-12-08','Pendente','Aguardando pagamento','teste',1,'teste parcelado'),(114,'2026-10-11','ficticia',10.00,'2026-12-11','Pendente','Aguardando pagamento','nenhuma',1,'tets'),(115,'2000-02-02','22',22.00,'2000-02-02','Pendente','Aguardando pagamento','Ã§Ã§',1,'Ã§Ã§');
/*!40000 ALTER TABLE `despesas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `documentos`
--

DROP TABLE IF EXISTS `documentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `documentos` (
  `id_documento` int NOT NULL AUTO_INCREMENT,
  `tipo_documento` varchar(35) NOT NULL,
  `data_envio` date NOT NULL,
  `status` varchar(30) NOT NULL,
  `arquivo` varchar(205) NOT NULL,
  `servico_id` int DEFAULT NULL,
  `despesa_id` int DEFAULT NULL,
  PRIMARY KEY (`id_documento`),
  KEY `servico_id` (`servico_id`),
  KEY `despesa_id` (`despesa_id`),
  CONSTRAINT `documentos_ibfk_1` FOREIGN KEY (`servico_id`) REFERENCES `servicos` (`id_servico`),
  CONSTRAINT `documentos_ibfk_2` FOREIGN KEY (`despesa_id`) REFERENCES `despesas` (`id_despesa`),
  CONSTRAINT `documentos_chk_1` CHECK ((((`servico_id` is not null) and (`despesa_id` is null)) or ((`servico_id` is null) and (`despesa_id` is not null))))
) ENGINE=InnoDB AUTO_INCREMENT=119 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `documentos`
--

LOCK TABLES `documentos` WRITE;
/*!40000 ALTER TABLE `documentos` DISABLE KEYS */;
INSERT INTO `documentos` VALUES (1,'Nota Fiscal','2026-10-03','Recebido','nota_fiscal_001.pdf',NULL,1),(101,'Nota Fiscal','2026-11-03','Recebido','nf_compra_101.pdf',NULL,101),(102,'Nota Fiscal','2026-11-03','Pendente','nf_compra_102.pdf',NULL,102),(103,'Nota Fiscal','2026-11-04','Recebido','nf_compra_103.pdf',NULL,103),(104,'Recibo','2026-11-04','Recebido','recibo_compra_104.pdf',NULL,104),(105,'Nota Fiscal','2026-11-06','Pendente','nf_compra_107.pdf',NULL,107),(106,'Nota Fiscal','2026-11-07','Pendente','nf_compra_109.pdf',NULL,109),(107,'Recibo de recebimento','2026-11-08','Gerado','documentos/recibo_de_recebimento_121.pdf',123,NULL),(108,'Recibo de recebimento','2026-11-08','Gerado','documentos/recibo_de_recebimento_122.pdf',112,NULL),(109,'Comprovante de pagamento','2026-11-08','Gerado','documentos/comprovante_de_pagamento_111.pdf',NULL,112),(110,'Recibo de recebimento','2026-11-08','Gerado','documentos/recibo_de_recebimento_123.pdf',102,NULL),(111,'Comprovante de pagamento','2026-11-08','Gerado','documentos/comprovante_de_pagamento_112.pdf',NULL,112),(112,'Recibo de recebimento','2026-11-08','Gerado','documentos/recibo_de_recebimento_124.pdf',125,NULL),(113,'Comprovante de pagamento','2026-11-08','Gerado','documentos/comprovante_de_pagamento_113.pdf',NULL,114),(114,'Comprovante de pagamento','2026-11-16','Gerado','documentos/comprovante_de_pagamento_114.pdf',NULL,112),(115,'Recibo de recebimento','2026-11-16','Gerado','documentos/recibo_de_recebimento_125.pdf',112,NULL),(116,'Recibo de recebimento','2026-11-16','Gerado','documentos/recibo_de_recebimento_126.pdf',102,NULL),(117,'Recibo de recebimento','2026-11-22','Gerado','documentos/recibo_de_recebimento_127.pdf',127,NULL),(118,'Recibo de recebimento','2026-11-22','Gerado','documentos/recibo_de_recebimento_128.pdf',127,NULL);
/*!40000 ALTER TABLE `documentos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pagamentos`
--

DROP TABLE IF EXISTS `pagamentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pagamentos` (
  `id_pagamento` int NOT NULL AUTO_INCREMENT,
  `despesa_id` int NOT NULL,
  `data_pagamento` date NOT NULL,
  `valor_pago` decimal(10,2) NOT NULL,
  `forma_pagamento` varchar(50) NOT NULL,
  `observacoes` varchar(245) DEFAULT NULL,
  PRIMARY KEY (`id_pagamento`),
  KEY `despesa_id` (`despesa_id`),
  CONSTRAINT `pagamentos_ibfk_1` FOREIGN KEY (`despesa_id`) REFERENCES `despesas` (`id_despesa`)
) ENGINE=InnoDB AUTO_INCREMENT=115 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pagamentos`
--

LOCK TABLES `pagamentos` WRITE;
/*!40000 ALTER TABLE `pagamentos` DISABLE KEYS */;
INSERT INTO `pagamentos` VALUES (1,1,'2026-10-03',15000.00,'Pix','Matéria prima para uso da Empresa'),(2,1,'2026-10-04',5.00,'Cartão','Pagamento Parcial de Teste'),(3,2,'2026-10-04',4000.00,'PIX','Teste pagamento parcial'),(4,2,'2026-10-05',11000.00,'Pix','Pagamento final da compra 2'),(5,3,'2026-10-05',20000.00,'Pix','teste'),(6,3,'2026-10-05',80000.00,'Pix','TESTE'),(101,101,'2026-11-03',850.00,'Pix','Pagamento integral'),(102,103,'2026-11-05',500.00,'Pix','Pagamento parcial'),(103,104,'2026-11-04',900.00,'Transferência','Pagamento integral de serviço'),(104,105,'2026-11-05',180.00,'Dinheiro','Frete pago'),(105,107,'2026-11-07',1000.00,'Pix','Primeira parte da compra'),(106,108,'2026-11-06',250.00,'Dinheiro','Pagamento de diária'),(107,110,'2026-11-07',150.00,'Pix','Transporte pago'),(108,113,'2026-11-11',30.00,'pix','1 parcela'),(109,113,'2026-11-11',40.00,'pix','2 parcela'),(110,113,'2026-11-11',30.00,'pix','3 parcela'),(111,112,'2026-10-11',100.00,'pix','teste'),(112,112,'2026-11-08',1.00,'pix','teste gerÃ§Ã£o automÃ¡tica'),(113,114,'2026-10-11',5.00,'pix','teste'),(114,112,'2000-10-10',1.00,'pix','...');
/*!40000 ALTER TABLE `pagamentos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recebimentos`
--

DROP TABLE IF EXISTS `recebimentos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recebimentos` (
  `id_recebimento` int NOT NULL AUTO_INCREMENT,
  `servicos_id_servico` int NOT NULL,
  `data_recebimento` date DEFAULT NULL,
  `valor_recebido` decimal(10,2) NOT NULL,
  `forma_recebimento` varchar(50) NOT NULL,
  `observacoes` varchar(245) DEFAULT NULL,
  PRIMARY KEY (`id_recebimento`),
  KEY `fk_recebimento_servico` (`servicos_id_servico`),
  CONSTRAINT `fk_recebimento_servico` FOREIGN KEY (`servicos_id_servico`) REFERENCES `servicos` (`id_servico`)
) ENGINE=InnoDB AUTO_INCREMENT=129 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recebimentos`
--

LOCK TABLES `recebimentos` WRITE;
/*!40000 ALTER TABLE `recebimentos` DISABLE KEYS */;
INSERT INTO `recebimentos` VALUES (101,101,'2026-11-05',3500.00,'Pix','Pagamento integral'),(102,102,'2026-11-05',1000.00,'Pix','Primeira parcela'),(103,104,'2026-11-06',5500.00,'Transferência','Pagamento integral'),(104,105,'2026-11-06',800.00,'Dinheiro','Pagamento parcial'),(105,107,'2026-11-07',3200.00,'Pix','Pagamento integral'),(106,108,'2026-11-08',1200.00,'Pix','Primeira parcela'),(107,110,'2026-11-08',1500.00,'Dinheiro','Pagamento integral'),(108,112,'2026-11-09',500.00,'Pix','Pagamento parcial'),(109,113,'2026-11-10',18000.00,'Pix','Pagamento integral'),(110,114,'2026-11-11',22500.00,'Transferência','Pagamento integral'),(111,115,'2026-11-12',12500.00,'Pix','Pagamento integral'),(112,116,'2026-11-13',16000.00,'Transferência','Pagamento integral'),(113,117,'2026-11-14',9500.00,'Pix','Pagamento integral'),(114,118,'2026-11-15',14000.00,'Dinheiro','Pagamento integral'),(115,119,'2026-11-16',11000.00,'Pix','Pagamento integral'),(116,120,'2026-11-17',17500.00,'Transferência','Pagamento integral'),(117,121,'2026-11-18',8500.00,'Pix','Pagamento integral'),(118,122,'2026-11-19',7135.00,'Pix','Pagamento integral'),(119,124,'2026-10-08',30.00,'pix','1 parcela'),(120,124,'2026-10-08',70.00,'pix','2 parcela'),(121,123,'2000-11-11',100.00,'pix','p'),(122,112,'2000-11-11',1.00,'pix','p'),(123,102,'2026-11-08',1.00,'pix','teste de geraÃ§Ã£o automÃ¡tica'),(124,125,'2026-10-11',5.00,'pix','teste'),(125,112,'2000-10-10',1.00,'pix','...'),(126,102,'2026-10-10',1000.00,'pix','...'),(127,127,'2026-11-22',500.00,'Pix','1 parcela'),(128,127,'2026-11-22',500.00,'Dinheiro','2 parcela');
/*!40000 ALTER TABLE `recebimentos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `servicos`
--

DROP TABLE IF EXISTS `servicos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `servicos` (
  `id_servico` int NOT NULL AUTO_INCREMENT,
  `cliente` varchar(150) NOT NULL,
  `descricao` varchar(200) DEFAULT NULL,
  `data_servico` date DEFAULT NULL,
  `valor_total` decimal(10,2) NOT NULL,
  `data_vencimento` date DEFAULT NULL,
  `status` varchar(30) DEFAULT NULL,
  `observacao` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id_servico`)
) ENGINE=InnoDB AUTO_INCREMENT=128 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `servicos`
--

LOCK TABLES `servicos` WRITE;
/*!40000 ALTER TABLE `servicos` DISABLE KEYS */;
INSERT INTO `servicos` VALUES (101,'Ana Paula Costa','Reforma de banheiro','2026-11-03',3500.00,'2026-11-10','Pago','Serviço concluído'),(102,'Roberto Lima','Instalação elétrica','2026-11-03',2800.00,'2026-11-12','Parcial','Aguardando restante'),(103,'Fernanda Souza','Pintura residencial','2026-11-04',4200.00,'2026-11-15','A receber','Pagamento pendente'),(104,'Carlos Mendes','Instalação de piso','2026-11-04',5500.00,'2026-11-15','Pago','Serviço concluído'),(105,'Patrícia Oliveira','Manutenção hidráulica','2026-11-05',1800.00,'2026-11-12','Parcial','Recebimento parcial'),(106,'Eduardo Santos','Reforma de cozinha','2026-11-05',8000.00,'2026-11-20','A receber','Aguardando pagamento'),(107,'Juliana Martins','Pintura de fachada','2026-11-06',3200.00,'2026-11-16','Pago','Serviço concluído'),(108,'Ricardo Alves','Instalação de portas','2026-11-06',2400.00,'2026-11-18','Parcial','Recebimento parcial'),(109,'Camila Rodrigues','Reforma de sala','2026-11-07',6500.00,'2026-11-20','A receber','Pagamento pendente'),(110,'Marcelo Ferreira','Serviço de acabamento','2026-11-07',1500.00,'2026-11-14','Pago','Serviço concluído'),(111,'Beatriz Carvalho','Instalação de revestimento','2026-11-08',4800.00,'2026-11-22','A receber','Pagamento pendente'),(112,'Paulo Henrique','Manutenção geral','2026-11-08',2000.00,'2026-11-18','Parcial','Recebimento parcial'),(113,'André Luiz','Reforma comercial','2026-11-10',18000.00,'2026-11-15','Pago','Serviço concluído e quitado'),(114,'Simone Ribeiro','Reforma residencial','2026-11-11',22500.00,'2026-11-16','Pago','Serviço concluído e quitado'),(115,'Felipe Martins','Instalação hidráulica','2026-11-12',12500.00,'2026-11-17','Pago','Serviço concluído e quitado'),(116,'Daniela Costa','Construção de área gourmet','2026-11-13',16000.00,'2026-11-18','Pago','Serviço concluído e quitado'),(117,'Gustavo Almeida','Pintura de imóvel','2026-11-14',9500.00,'2026-11-19','Pago','Serviço concluído e quitado'),(118,'Renata Oliveira','Instalação de revestimentos','2026-11-15',14000.00,'2026-11-20','Pago','Serviço concluído e quitado'),(119,'Bruno Carvalho','Manutenção predial','2026-11-16',11000.00,'2026-11-21','Pago','Serviço concluído e quitado'),(120,'Aline Ferreira','Reforma de cozinha','2026-11-17',17500.00,'2026-11-22','Pago','Serviço concluído e quitado'),(121,'Marcelo Santos','Instalação de portas e janelas','2026-11-18',8500.00,'2026-11-23','Pago','Serviço concluído e quitado'),(122,'Luciana Mendes','Serviço de acabamento','2026-11-19',7135.00,'2026-11-24','Pago','Serviço concluído e quitado'),(123,'ana','instalação','2026-10-05',100.00,'2026-12-05','Pago','...'),(124,'teste recebimento','teste','2026-10-08',100.00,'2026-12-08','Pago','teste'),(125,'ficticio','teste','2026-10-11',10.00,'2026-12-11','Parcial','teste'),(126,'Ã§Ã§','Ã§Ã§','2000-02-02',22.00,'2000-02-02','A receber','~~'),(127,'Douglas Costa','instalar lampada','2026-11-22',1000.00,'2026-12-22','Pago','pagamento a prazo');
/*!40000 ALTER TABLE `servicos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario` (
  `idUsuário` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(100) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `senha_hash` varchar(255) NOT NULL,
  `setor` varchar(45) NOT NULL,
  `tipo_acesso` varchar(45) NOT NULL,
  PRIMARY KEY (`idUsuário`),
  UNIQUE KEY `uk_usuario_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES (1,'José','jose@gmail.com','$2a$12$aaq6RoEskloj7B4/m/4VyuELmJCNS1roaD13kHVuWvibNTzMeBLhm','Compras','Administração'),(2,'Usuario Teste','teste_1792111835053728@exemplo.com','$2a$12$6.uOlRVoMGBFy9jRmSJqBezC1iFIL9N7mrX36gGsuKdmEf5oU7RKu','Compras','Teste'),(3,'Usuario Financeiro','financeiro.teste@exemplo.com','$2a$12$85Z8BMzYWlRA/KGGQYXGVOouR0JbKatApt3/F6Rl475LbtqH6K55C','Financeiro','Financeiro'),(5,'Usuario Teste','teste_1793942573031422@exemplo.com','$2a$12$GQRIr5q2fjHYfFFjeH.vz.ZdBHwgU8qeGnwWUGMmJ1QanGxiCIe96','Despesas','Teste'),(6,'Usuario Financeiro','financeiro_1793942602733641@exemplo.com','$2a$12$FOcRGJkw2L1VM.eUM9bXfOJkHNANC3NElm9pBZMW7bm55zkTDWfbW','Financeiro','Financeiro'),(7,'Usuario Teste','teste_1794110756692477@exemplo.com','$2a$12$vjHTBSFOZOB78NAWhZxqgOhlnkdlys0BGp2cKpskgiBulKrS5ee1.','Despesas','Teste'),(8,'Usuario Financeiro','financeiro_1794110824251308@exemplo.com','$2a$12$c/t5/d6FdMEbc2RLuvxNCer7DfHgBX0TCDLcxwND2.Wmc2KADIsbG','Financeiro','Financeiro'),(9,'Usuario Teste','teste_1794153753584490@exemplo.com','$2a$12$rUSkltQ2exUJ7eTDd5T.4.eqovAWncPQl6NeI/rLlMxtc1bQwzEHO','Despesas','Teste');
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `vw_relatorio_financeiro`
--

DROP TABLE IF EXISTS `vw_relatorio_financeiro`;
/*!50001 DROP VIEW IF EXISTS `vw_relatorio_financeiro`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_relatorio_financeiro` AS SELECT 
 1 AS `id_despesa`,
 1 AS `data_despesa`,
 1 AS `descricao`,
 1 AS `categoria_despesa`,
 1 AS `valor_total`,
 1 AS `data_vencimento`,
 1 AS `status`,
 1 AS `situacao_despesa`,
 1 AS `total_pago`,
 1 AS `saldo_restante`,
 1 AS `situacao_pagamento`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_relatorio_servicos`
--

DROP TABLE IF EXISTS `vw_relatorio_servicos`;
/*!50001 DROP VIEW IF EXISTS `vw_relatorio_servicos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_relatorio_servicos` AS SELECT 
 1 AS `id_servico`,
 1 AS `cliente`,
 1 AS `descricao`,
 1 AS `data_servico`,
 1 AS `valor_total`,
 1 AS `data_vencimento`,
 1 AS `total_recebido`,
 1 AS `saldo_restante`,
 1 AS `situacao_recebimento`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_resumo_financeiro`
--

DROP TABLE IF EXISTS `vw_resumo_financeiro`;
/*!50001 DROP VIEW IF EXISTS `vw_resumo_financeiro`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_resumo_financeiro` AS SELECT 
 1 AS `total_servicos`,
 1 AS `total_recebido`,
 1 AS `total_despesas`,
 1 AS `total_pago`,
 1 AS `saldo_a_receber`,
 1 AS `saldo_a_pagar`,
 1 AS `resultado_caixa`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `vw_relatorio_financeiro`
--

/*!50001 DROP VIEW IF EXISTS `vw_relatorio_financeiro`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_relatorio_financeiro` AS select `d`.`id_despesa` AS `id_despesa`,`d`.`data_despesa` AS `data_despesa`,`d`.`descricao` AS `descricao`,`d`.`categoria_despesa` AS `categoria_despesa`,`d`.`valor_total` AS `valor_total`,`d`.`data_vencimento` AS `data_vencimento`,`d`.`status` AS `status`,`d`.`situacao_despesa` AS `situacao_despesa`,coalesce(`p`.`total_pago`,0) AS `total_pago`,(`d`.`valor_total` - coalesce(`p`.`total_pago`,0)) AS `saldo_restante`,(case when (coalesce(`p`.`total_pago`,0) = 0) then 'Aguardando Pagamento' when (coalesce(`p`.`total_pago`,0) < `d`.`valor_total`) then 'Pagamento Parcial' when (coalesce(`p`.`total_pago`,0) = `d`.`valor_total`) then 'Pagamento Realizado' else 'Pagamento Excedente' end) AS `situacao_pagamento` from (`despesas` `d` left join (select `pagamentos`.`despesa_id` AS `despesa_id`,sum(`pagamentos`.`valor_pago`) AS `total_pago` from `pagamentos` group by `pagamentos`.`despesa_id`) `p` on((`p`.`despesa_id` = `d`.`id_despesa`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_relatorio_servicos`
--

/*!50001 DROP VIEW IF EXISTS `vw_relatorio_servicos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_relatorio_servicos` AS select `s`.`id_servico` AS `id_servico`,`s`.`cliente` AS `cliente`,`s`.`descricao` AS `descricao`,`s`.`data_servico` AS `data_servico`,`s`.`valor_total` AS `valor_total`,`s`.`data_vencimento` AS `data_vencimento`,coalesce(`r`.`total_recebido`,0) AS `total_recebido`,(`s`.`valor_total` - coalesce(`r`.`total_recebido`,0)) AS `saldo_restante`,(case when (coalesce(`r`.`total_recebido`,0) = 0) then 'Aguardando Recebimento' when (coalesce(`r`.`total_recebido`,0) < `s`.`valor_total`) then 'Recebimento Parcial' when (coalesce(`r`.`total_recebido`,0) = `s`.`valor_total`) then 'Recebimento Quitado' else 'Recebimento Excedente' end) AS `situacao_recebimento` from (`servicos` `s` left join (select `recebimentos`.`servicos_id_servico` AS `servicos_id_servico`,sum(`recebimentos`.`valor_recebido`) AS `total_recebido` from `recebimentos` group by `recebimentos`.`servicos_id_servico`) `r` on((`r`.`servicos_id_servico` = `s`.`id_servico`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_resumo_financeiro`
--

/*!50001 DROP VIEW IF EXISTS `vw_resumo_financeiro`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_resumo_financeiro` AS select (select coalesce(sum(`servicos`.`valor_total`),0) from `servicos`) AS `total_servicos`,(select coalesce(sum(`recebimentos`.`valor_recebido`),0) from `recebimentos`) AS `total_recebido`,(select coalesce(sum(`despesas`.`valor_total`),0) from `despesas`) AS `total_despesas`,(select coalesce(sum(`pagamentos`.`valor_pago`),0) from `pagamentos`) AS `total_pago`,((select coalesce(sum(`servicos`.`valor_total`),0) from `servicos`) - (select coalesce(sum(`recebimentos`.`valor_recebido`),0) from `recebimentos`)) AS `saldo_a_receber`,((select coalesce(sum(`despesas`.`valor_total`),0) from `despesas`) - (select coalesce(sum(`pagamentos`.`valor_pago`),0) from `pagamentos`)) AS `saldo_a_pagar`,((select coalesce(sum(`recebimentos`.`valor_recebido`),0) from `recebimentos`) - (select coalesce(sum(`pagamentos`.`valor_pago`),0) from `pagamentos`)) AS `resultado_caixa` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-26 15:27:23

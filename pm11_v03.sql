-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Хост: 127.0.0.1
-- Время создания: Дек 17 2026 г., 18:33
-- Версия сервера: 10.11.19-MariaDB
-- Версия PHP: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- База данных: `pm11_v03`
--

DELIMITER $$
--
-- Процедуры
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `place_order` (IN `p_customer_id` BIGINT, IN `p_item_id` BIGINT, IN `p_quantity` INT, OUT `p_order_id` BIGINT)   BEGIN
    DECLARE v_available INT;
    DECLARE v_price DECIMAL(12,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Количество должно быть больше нуля';
    END IF;
    START TRANSACTION;
    SELECT s.available, p.price INTO v_available, v_price
    FROM stock_item s
    JOIN product p ON p.product_id = s.product_id
    WHERE s.item_id = p_item_id
    FOR UPDATE;
    IF v_available IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Размерная позиция не найдена';
    END IF;
    IF v_available < p_quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Недостаточно товара на складе';
    END IF;
    INSERT INTO sales_order(customer_id) VALUES (p_customer_id);
    SET p_order_id = LAST_INSERT_ID();
    INSERT INTO order_line(order_id, item_id, quantity, unit_price)
    VALUES (p_order_id, p_item_id, p_quantity, v_price);
    UPDATE stock_item
    SET available = available - p_quantity
    WHERE item_id = p_item_id;
    COMMIT;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Структура таблицы `app_role`
--

CREATE TABLE `app_role` (
  `role_id` bigint(20) NOT NULL,
  `name` varchar(80) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `app_role`
--

INSERT INTO `app_role` (`role_id`, `name`) VALUES
(1, 'Клиент');

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `catalog`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `catalog` (
`item_id` bigint(20)
,`category` varchar(120)
,`subcategory` varchar(120)
,`manufacturer` varchar(120)
,`product` varchar(200)
,`size` varchar(30)
,`price` decimal(12,2)
,`available` int(11)
,`image_path` varchar(255)
,`description` text
,`composition` text
);

-- --------------------------------------------------------

--
-- Структура таблицы `category`
--

CREATE TABLE `category` (
  `category_id` bigint(20) NOT NULL,
  `name` varchar(120) NOT NULL CHECK (trim(`name`) <> '')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `category`
--

INSERT INTO `category` (`category_id`, `name`) VALUES
(1, 'Верхняя одежда');

-- --------------------------------------------------------

--
-- Структура таблицы `customer`
--

CREATE TABLE `customer` (
  `customer_id` bigint(20) NOT NULL,
  `login` varchar(80) NOT NULL,
  `last_name` varchar(80) NOT NULL,
  `first_name` varchar(80) NOT NULL,
  `patronymic` varchar(80) NOT NULL DEFAULT '',
  `role_id` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `customer`
--

INSERT INTO `customer` (`customer_id`, `login`, `last_name`, `first_name`, `patronymic`, `role_id`) VALUES
(1, 'buyer', 'Петрова', 'Анна', 'Сергеевна', 1),
(2, 'client', 'Иванов', 'Иван', 'Иванович', 1);

-- --------------------------------------------------------

--
-- Структура таблицы `manufacturer`
--

CREATE TABLE `manufacturer` (
  `manufacturer_id` bigint(20) NOT NULL,
  `name` varchar(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `manufacturer`
--

INSERT INTO `manufacturer` (`manufacturer_id`, `name`) VALUES
(1, 'Учебная фабрика');

-- --------------------------------------------------------

--
-- Структура таблицы `order_line`
--

CREATE TABLE `order_line` (
  `order_id` bigint(20) NOT NULL,
  `item_id` bigint(20) NOT NULL,
  `quantity` int(11) NOT NULL CHECK (`quantity` > 0),
  `unit_price` decimal(12,2) NOT NULL CHECK (`unit_price` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `order_line`
--

INSERT INTO `order_line` (`order_id`, `item_id`, `quantity`, `unit_price`) VALUES
(1, 5, 1, 103.00),
(2, 5, 2, 103.00);

-- --------------------------------------------------------

--
-- Дублирующая структура для представления `order_totals`
-- (См. Ниже фактическое представление)
--
CREATE TABLE `order_totals` (
`order_id` bigint(20)
,`ordered_at` datetime
,`login` varchar(80)
,`full_name` varchar(242)
,`items_count` bigint(21)
,`total_units` decimal(32,0)
,`total_sum` decimal(44,2)
);

-- --------------------------------------------------------

--
-- Структура таблицы `product`
--

CREATE TABLE `product` (
  `product_id` bigint(20) NOT NULL,
  `subcategory_id` bigint(20) NOT NULL,
  `manufacturer_id` bigint(20) NOT NULL,
  `name` varchar(200) NOT NULL,
  `image_path` varchar(255) NOT NULL DEFAULT '',
  `description` text NOT NULL,
  `composition` text NOT NULL,
  `price` decimal(12,2) NOT NULL CHECK (`price` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `product`
--

INSERT INTO `product` (`product_id`, `subcategory_id`, `manufacturer_id`, `name`, `image_path`, `description`, `composition`, `price`) VALUES
(1, 1, 1, 'Комбинезон детский', '', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 23.00),
(2, 1, 1, 'Комбинезон детский — усиленная модель', '', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 223.00),
(3, 1, 1, 'Куртка детская', '', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', 103.00),
(4, 1, 1, 'Куртка детская — облегчённая модель', '', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', 12.00),
(5, 1, 1, 'Куртка детская — резервная модель', '', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', 53.00);

-- --------------------------------------------------------

--
-- Структура таблицы `sales_order`
--

CREATE TABLE `sales_order` (
  `order_id` bigint(20) NOT NULL,
  `customer_id` bigint(20) NOT NULL,
  `ordered_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `sales_order`
--

INSERT INTO `sales_order` (`order_id`, `customer_id`, `ordered_at`) VALUES
(2, 1, '2026-12-16 22:43:35'),
(1, 2, '2026-09-01 10:00:00');

-- --------------------------------------------------------

--
-- Структура таблицы `size`
--

CREATE TABLE `size` (
  `size_id` bigint(20) NOT NULL,
  `label` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `size`
--

INSERT INTO `size` (`size_id`, `label`) VALUES
(1, '110'),
(2, '116');

-- --------------------------------------------------------

--
-- Структура таблицы `stg_orders`
--

CREATE TABLE `stg_orders` (
  `order_id` text DEFAULT NULL,
  `ordered_at` text DEFAULT NULL,
  `full_name` text DEFAULT NULL,
  `category` text DEFAULT NULL,
  `name` text DEFAULT NULL,
  `manufacturer` text DEFAULT NULL,
  `size` text DEFAULT NULL,
  `quantity` text DEFAULT NULL,
  `unit_price` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `stg_orders`
--

INSERT INTO `stg_orders` (`order_id`, `ordered_at`, `full_name`, `category`, `name`, `manufacturer`, `size`, `quantity`, `unit_price`) VALUES
('1', '2026-09-01 10:00:00', 'Иванов Иван Иванович', 'Верхняя одежда', 'Куртка детская', 'Учебная фабрика', '110', '1', '103');

-- --------------------------------------------------------

--
-- Структура таблицы `stg_products`
--

CREATE TABLE `stg_products` (
  `category` text DEFAULT NULL,
  `subcategory` text DEFAULT NULL,
  `image_path` text DEFAULT NULL,
  `name` text DEFAULT NULL,
  `manufacturer` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `composition` text DEFAULT NULL,
  `price` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `stg_products`
--

INSERT INTO `stg_products` (`category`, `subcategory`, `image_path`, `name`, `manufacturer`, `description`, `composition`, `price`) VALUES
('Верхняя одежда', 'Основной ассортимент', '', 'Куртка детская', 'Учебная фабрика', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', '103'),
('Верхняя одежда', 'Основной ассортимент', '', 'Комбинезон детский', 'Учебная фабрика', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', '23'),
('Верхняя одежда', 'Основной ассортимент', '', 'Куртка детская — облегчённая модель', 'Учебная фабрика', 'Водостойкий материал, модель для ежедневного использования.', 'Текстиль и полимер', '12'),
('Верхняя одежда', 'Основной ассортимент', '', 'Комбинезон детский — усиленная модель', 'Учебная фабрика', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', '223'),
('Верхняя одежда', 'Основной ассортимент', '', 'Куртка детская — резервная модель', 'Учебная фабрика', 'Базовая модель для регулярного использования.', 'Текстиль и полимер', '53');

-- --------------------------------------------------------

--
-- Структура таблицы `stg_sizes`
--

CREATE TABLE `stg_sizes` (
  `label` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `stg_sizes`
--

INSERT INTO `stg_sizes` (`label`) VALUES
('110'),
('116');

-- --------------------------------------------------------

--
-- Структура таблицы `stg_stock`
--

CREATE TABLE `stg_stock` (
  `name` text DEFAULT NULL,
  `manufacturer` text DEFAULT NULL,
  `size` text DEFAULT NULL,
  `available` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `stg_stock`
--

INSERT INTO `stg_stock` (`name`, `manufacturer`, `size`, `available`) VALUES
('Куртка детская', 'Учебная фабрика', '110', '5'),
('Куртка детская', 'Учебная фабрика', '116', '3'),
('Комбинезон детский', 'Учебная фабрика', '110', '2'),
('Комбинезон детский', 'Учебная фабрика', '116', '1'),
('Куртка детская — облегчённая модель', 'Учебная фабрика', '110', '2'),
('Куртка детская — облегчённая модель', 'Учебная фабрика', '116', '1'),
('Комбинезон детский — усиленная модель', 'Учебная фабрика', '110', '2'),
('Комбинезон детский — усиленная модель', 'Учебная фабрика', '116', '1'),
('Куртка детская — резервная модель', 'Учебная фабрика', '110', '2'),
('Куртка детская — резервная модель', 'Учебная фабрика', '116', '0');

-- --------------------------------------------------------

--
-- Структура таблицы `stg_users`
--

CREATE TABLE `stg_users` (
  `last_name` text DEFAULT NULL,
  `first_name` text DEFAULT NULL,
  `patronymic` text DEFAULT NULL,
  `login` text DEFAULT NULL,
  `role` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `stg_users`
--

INSERT INTO `stg_users` (`last_name`, `first_name`, `patronymic`, `login`, `role`) VALUES
('Иванов', 'Иван', 'Иванович', 'client', 'Клиент'),
('Петрова', 'Анна', 'Сергеевна', 'buyer', 'Клиент');

-- --------------------------------------------------------

--
-- Структура таблицы `stock_item`
--

CREATE TABLE `stock_item` (
  `item_id` bigint(20) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `size_id` bigint(20) NOT NULL,
  `available` int(11) NOT NULL CHECK (`available` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `stock_item`
--

INSERT INTO `stock_item` (`item_id`, `product_id`, `size_id`, `available`) VALUES
(1, 1, 1, 2),
(2, 1, 2, 1),
(3, 2, 1, 2),
(4, 2, 2, 1),
(5, 3, 1, 3),
(6, 3, 2, 3),
(7, 4, 1, 2),
(8, 4, 2, 1),
(9, 5, 1, 2),
(10, 5, 2, 0);

-- --------------------------------------------------------

--
-- Структура таблицы `subcategory`
--

CREATE TABLE `subcategory` (
  `subcategory_id` bigint(20) NOT NULL,
  `category_id` bigint(20) NOT NULL,
  `name` varchar(120) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;

--
-- Дамп данных таблицы `subcategory`
--

INSERT INTO `subcategory` (`subcategory_id`, `category_id`, `name`) VALUES
(1, 1, 'Основной ассортимент');

--
-- Индексы сохранённых таблиц
--

--
-- Индексы таблицы `app_role`
--
ALTER TABLE `app_role`
  ADD PRIMARY KEY (`role_id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Индексы таблицы `category`
--
ALTER TABLE `category`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Индексы таблицы `customer`
--
ALTER TABLE `customer`
  ADD PRIMARY KEY (`customer_id`),
  ADD UNIQUE KEY `login` (`login`),
  ADD KEY `role_id` (`role_id`);

--
-- Индексы таблицы `manufacturer`
--
ALTER TABLE `manufacturer`
  ADD PRIMARY KEY (`manufacturer_id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Индексы таблицы `order_line`
--
ALTER TABLE `order_line`
  ADD PRIMARY KEY (`order_id`,`item_id`),
  ADD KEY `item_id` (`item_id`);

--
-- Индексы таблицы `product`
--
ALTER TABLE `product`
  ADD PRIMARY KEY (`product_id`),
  ADD UNIQUE KEY `name` (`name`,`manufacturer_id`),
  ADD KEY `subcategory_id` (`subcategory_id`),
  ADD KEY `manufacturer_id` (`manufacturer_id`);

--
-- Индексы таблицы `sales_order`
--
ALTER TABLE `sales_order`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `ix_order_customer_date` (`customer_id`,`ordered_at`);

--
-- Индексы таблицы `size`
--
ALTER TABLE `size`
  ADD PRIMARY KEY (`size_id`),
  ADD UNIQUE KEY `label` (`label`);

--
-- Индексы таблицы `stock_item`
--
ALTER TABLE `stock_item`
  ADD PRIMARY KEY (`item_id`),
  ADD UNIQUE KEY `product_id` (`product_id`,`size_id`),
  ADD KEY `size_id` (`size_id`);

--
-- Индексы таблицы `subcategory`
--
ALTER TABLE `subcategory`
  ADD PRIMARY KEY (`subcategory_id`),
  ADD UNIQUE KEY `category_id` (`category_id`,`name`);

--
-- AUTO_INCREMENT для сохранённых таблиц
--

--
-- AUTO_INCREMENT для таблицы `app_role`
--
ALTER TABLE `app_role`
  MODIFY `role_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT для таблицы `category`
--
ALTER TABLE `category`
  MODIFY `category_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT для таблицы `customer`
--
ALTER TABLE `customer`
  MODIFY `customer_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT для таблицы `manufacturer`
--
ALTER TABLE `manufacturer`
  MODIFY `manufacturer_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT для таблицы `product`
--
ALTER TABLE `product`
  MODIFY `product_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT для таблицы `sales_order`
--
ALTER TABLE `sales_order`
  MODIFY `order_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT для таблицы `size`
--
ALTER TABLE `size`
  MODIFY `size_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT для таблицы `stock_item`
--
ALTER TABLE `stock_item`
  MODIFY `item_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT для таблицы `subcategory`
--
ALTER TABLE `subcategory`
  MODIFY `subcategory_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

-- --------------------------------------------------------

--
-- Структура для представления `catalog`
--
DROP TABLE IF EXISTS `catalog`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `catalog`  AS SELECT `s`.`item_id` AS `item_id`, `c`.`name` AS `category`, `sc`.`name` AS `subcategory`, `m`.`name` AS `manufacturer`, `p`.`name` AS `product`, `z`.`label` AS `size`, `p`.`price` AS `price`, `s`.`available` AS `available`, `p`.`image_path` AS `image_path`, `p`.`description` AS `description`, `p`.`composition` AS `composition` FROM (((((`stock_item` `s` join `product` `p` on(`p`.`product_id` = `s`.`product_id`)) join `subcategory` `sc` on(`sc`.`subcategory_id` = `p`.`subcategory_id`)) join `category` `c` on(`c`.`category_id` = `sc`.`category_id`)) join `manufacturer` `m` on(`m`.`manufacturer_id` = `p`.`manufacturer_id`)) join `size` `z` on(`z`.`size_id` = `s`.`size_id`)) ;

-- --------------------------------------------------------

--
-- Структура для представления `order_totals`
--
DROP TABLE IF EXISTS `order_totals`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `order_totals`  AS SELECT `o`.`order_id` AS `order_id`, `o`.`ordered_at` AS `ordered_at`, `c`.`login` AS `login`, concat_ws(' ',`c`.`last_name`,`c`.`first_name`,nullif(`c`.`patronymic`,'')) AS `full_name`, count(`l`.`item_id`) AS `items_count`, sum(`l`.`quantity`) AS `total_units`, sum(`l`.`quantity` * `l`.`unit_price`) AS `total_sum` FROM ((`sales_order` `o` join `customer` `c` on(`c`.`customer_id` = `o`.`customer_id`)) left join `order_line` `l` on(`l`.`order_id` = `o`.`order_id`)) GROUP BY `o`.`order_id`, `o`.`ordered_at`, `c`.`login`, `c`.`last_name`, `c`.`first_name`, `c`.`patronymic` ;

--
-- Ограничения внешнего ключа сохраненных таблиц
--

--
-- Ограничения внешнего ключа таблицы `customer`
--
ALTER TABLE `customer`
  ADD CONSTRAINT `customer_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `app_role` (`role_id`);

--
-- Ограничения внешнего ключа таблицы `order_line`
--
ALTER TABLE `order_line`
  ADD CONSTRAINT `order_line_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `sales_order` (`order_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_line_ibfk_2` FOREIGN KEY (`item_id`) REFERENCES `stock_item` (`item_id`);

--
-- Ограничения внешнего ключа таблицы `product`
--
ALTER TABLE `product`
  ADD CONSTRAINT `product_ibfk_1` FOREIGN KEY (`subcategory_id`) REFERENCES `subcategory` (`subcategory_id`),
  ADD CONSTRAINT `product_ibfk_2` FOREIGN KEY (`manufacturer_id`) REFERENCES `manufacturer` (`manufacturer_id`);

--
-- Ограничения внешнего ключа таблицы `sales_order`
--
ALTER TABLE `sales_order`
  ADD CONSTRAINT `sales_order_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`);

--
-- Ограничения внешнего ключа таблицы `stock_item`
--
ALTER TABLE `stock_item`
  ADD CONSTRAINT `stock_item_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `product` (`product_id`),
  ADD CONSTRAINT `stock_item_ibfk_2` FOREIGN KEY (`size_id`) REFERENCES `size` (`size_id`);

--
-- Ограничения внешнего ключа таблицы `subcategory`
--
ALTER TABLE `subcategory`
  ADD CONSTRAINT `subcategory_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `category` (`category_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

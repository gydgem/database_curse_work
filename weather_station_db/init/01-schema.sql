-- Таблица регионов
CREATE TABLE REGION (
    id_region SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    climate_zone VARCHAR(255) NOT NULL,
    area_km2 REAL NOT NULL
);

-- Таблица владельцев
CREATE TABLE OWNER (
    id_owner SERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(255) NOT NULL,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE
);

-- Таблица моделей станций
CREATE TABLE STATION_MODEL (
    id_model SERIAL PRIMARY KEY,
    manufacturer VARCHAR(255) NOT NULL,
    model_name VARCHAR(255) NOT NULL,
    protocol VARCHAR(255) NOT NULL
);

-- Таблица лицензий
CREATE TABLE LICENSE (
    id_license SERIAL PRIMARY KEY,
    license_number VARCHAR(100) NOT NULL UNIQUE,
    issue_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    type VARCHAR(255) NOT NULL
);

-- Таблица датчиков (базовая)
CREATE TABLE SENSOR (
    id_sensor SERIAL PRIMARY KEY,
    manufacturer VARCHAR(255) NOT NULL,
    accuracy NUMERIC NOT NULL,
    sensor_type VARCHAR(50) NOT NULL CHECK (sensor_type IN ('temperature', 'pressure'))
);

-- Таблица метеостанций
CREATE TABLE STATION (
    id_station SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    latitude NUMERIC NOT NULL,
    longitude NUMERIC NOT NULL,
    altitude REAL NOT NULL,
    status VARCHAR(50) NOT NULL,
    install_date DATE NOT NULL,
    id_owner INTEGER NOT NULL,
    id_model INTEGER NOT NULL,
    id_license INTEGER NOT NULL UNIQUE,
    FOREIGN KEY (id_owner) REFERENCES OWNER(id_owner) ON DELETE RESTRICT,
    FOREIGN KEY (id_model) REFERENCES STATION_MODEL(id_model) ON DELETE RESTRICT,
    FOREIGN KEY (id_license) REFERENCES LICENSE(id_license) ON DELETE RESTRICT
);

-- Специализация: датчик температуры
CREATE TABLE TEMP_SENSOR (
    id_sensor INTEGER PRIMARY KEY,
    temp_min NUMERIC NOT NULL,
    temp_max NUMERIC NOT NULL,
    unit VARCHAR(10) NOT NULL,
    FOREIGN KEY (id_sensor) REFERENCES SENSOR(id_sensor) ON DELETE CASCADE
);

-- Специализация: датчик давления
CREATE TABLE PRESSURE_SENSOR (
    id_sensor INTEGER PRIMARY KEY,
    pressure_min NUMERIC NOT NULL,
    pressure_max NUMERIC NOT NULL,
    sensitivity NUMERIC NOT NULL,
    FOREIGN KEY (id_sensor) REFERENCES SENSOR(id_sensor) ON DELETE CASCADE
);

-- Измерения
CREATE TABLE MEASUREMENT (
    id_station INTEGER NOT NULL,
    measured_at TIMESTAMP NOT NULL,
    temperature NUMERIC NOT NULL,
    humidity NUMERIC NOT NULL,
    pressure NUMERIC NOT NULL,
    wind_speed NUMERIC NOT NULL,
    PRIMARY KEY (id_station, measured_at),
    FOREIGN KEY (id_station) REFERENCES STATION(id_station) ON DELETE CASCADE
);

-- Связь регион-станция (многие ко многим)
CREATE TABLE REGION_STATION (
    id_region INTEGER NOT NULL,
    id_station INTEGER NOT NULL,
    association_date DATE NOT NULL,
    PRIMARY KEY (id_region, id_station),
    FOREIGN KEY (id_region) REFERENCES REGION(id_region) ON DELETE CASCADE,
    FOREIGN KEY (id_station) REFERENCES STATION(id_station) ON DELETE CASCADE
);

-- Оснащение станции датчиками
CREATE TABLE STATION_SENSOR (
    id_station INTEGER NOT NULL,
    id_sensor INTEGER NOT NULL,
    install_date DATE NOT NULL,
    PRIMARY KEY (id_station, id_sensor),
    FOREIGN KEY (id_station) REFERENCES STATION(id_station) ON DELETE CASCADE,
    FOREIGN KEY (id_sensor) REFERENCES SENSOR(id_sensor) ON DELETE CASCADE
);

-- Соседние станции
CREATE TABLE STATION_NEIGHBOR (
    id_station INTEGER NOT NULL,
    id_neighbor INTEGER NOT NULL,
    distance_km REAL NOT NULL,
    PRIMARY KEY (id_station, id_neighbor),
    FOREIGN KEY (id_station) REFERENCES STATION(id_station) ON DELETE CASCADE,
    FOREIGN KEY (id_neighbor) REFERENCES STATION(id_station) ON DELETE CASCADE,
    CHECK (id_station <> id_neighbor)
);

-- Индексы для внешних ключей (оптимизация производительности)
CREATE INDEX idx_station_owner ON STATION(id_owner);
CREATE INDEX idx_station_model ON STATION(id_model);
CREATE INDEX idx_station_license ON STATION(id_license);
CREATE INDEX idx_measurement_station ON MEASUREMENT(id_station);
CREATE INDEX idx_region_station_region ON REGION_STATION(id_region);
CREATE INDEX idx_region_station_station ON REGION_STATION(id_station);
CREATE INDEX idx_station_sensor_station ON STATION_SENSOR(id_station);
CREATE INDEX idx_station_sensor_sensor ON STATION_SENSOR(id_sensor);
CREATE INDEX idx_station_neighbor_station ON STATION_NEIGHBOR(id_station);
CREATE INDEX idx_station_neighbor_neighbor ON STATION_NEIGHBOR(id_neighbor);

-- Комментарии к таблицам (для документации)
COMMENT ON TABLE REGION IS 'Регионы, где расположены метеостанции';
COMMENT ON TABLE OWNER IS 'Владельцы метеостанций';
COMMENT ON TABLE STATION_MODEL IS 'Модели метеостанций';
COMMENT ON TABLE LICENSE IS 'Лицензии на эксплуатацию метеостанции';
COMMENT ON TABLE SENSOR IS 'Датчики (температуры или давления)';
COMMENT ON TABLE STATION IS 'Метеостанции';
COMMENT ON TABLE TEMP_SENSOR IS 'Специфичные свойства датчиков температуры';
COMMENT ON TABLE PRESSURE_SENSOR IS 'Специфичные свойства датчиков давления';
COMMENT ON TABLE MEASUREMENT IS 'Измерения, производимые станцией';
COMMENT ON TABLE REGION_STATION IS 'Связь станций с регионами';
COMMENT ON TABLE STATION_SENSOR IS 'Оснащение станции датчиками';
COMMENT ON TABLE STATION_NEIGHBOR IS 'Соседние станции с расстоянием';
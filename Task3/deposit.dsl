workspace {
    description "Банк Стандарт"

    model {

        group enterprise {

            employee_cc = person "Менеджер call-center" {
                tags "Person"
            }
            employee_bank = person "Менеджер бэк-офиса" {
                tags "Person"
            }
            client = person "Клиент" {
                tags "Person"
            }

            call_center_web = element "Call center resource" "" "" "Browser"
            abs_desktop = element "АБС Программа" "" "" "Desktop"
            internet_bank_web = element "IBank resource" "" "" "Browser"

            telecom = element "Телеком-оператор" "" "" "External"

            bankSystem = softwareSystem "Банк Стандарт" {

                broker = container "Kafka" "" "" "Broker"

                employee_bank -> abs_desktop "Работа с заявками/реестром"
                employee_cc -> call_center_web "Работа с заявками клиента"

                client -> internet_bank_web "Просмотр депозитов" "HTTPS"
                client -> internet_bank_web "Оформление заявки" "HTTPS"
                client -> internet_bank_web "Подтверждение заявки" "HTTPS"

                group "Call center" {
                    call_center_server = container "Call-center server" {
                        technology "Java, React"
                    }

                    call_center_database = container "Call-center DB" {
                        tags "Database"

                        technology "PostgreSQL"
                    }

                    call_center_cache = container "Call-center cache" {
                        tags "Cache"

                        technology "Redis"
                    }

                    call_center_web -> call_center_server "Запрос" "HTTP"

                    call_center_server -> call_center_cache "Часто используемые данные" "TCP"
                    call_center_server -> call_center_database "Заявки" "SQL"
                    call_center_server -> broker "Новая заявка" "TCP"
                }

                group "АБС" {
                    abs_server = container "ABS server" {
                        technology "Delphi"
                    }

                    abs_database = container "ABS DB" {
                        tags "Database"

                        technology "Oracle"

                        abs_server -> this "Ставки/заявки" "SQL"
                    }

                    abs_desktop -> abs_server "Выполнение запросов/команд"
                    broker -> abs_server "Заявка" "TCP"
                }

                group "Интернет-банк" {
                    internet_bank_server = container "IBank server" {
                        technology "ASP.NET MVC 4.5"
                    }

                    internet_bank_database = container "IBank DB" {
                        tags "Database"

                        technology "MySQL"
                    }

                    internet_bank_cache = container "IBank cache" {
                        tags "Cache"

                        technology "Redis"
                    }

                    internet_bank_web -> internet_bank_server "Запрос" "HTTP"

                    internet_bank_server -> internet_bank_cache "Часто используемые данные" "TCP"
                    internet_bank_server -> internet_bank_database "Депозиты" "SQL"
                    internet_bank_server -> broker "Новая заявка" "TCP"
                }

                sms_gateway = container "СМС-шлюз телеком-оператора" {
                    internet_bank_server -> this "Подтверждение заявки"
                    abs_server -> this "Информирование о состоянии заявки"
                    this -> telecom "Передача данных для отправки"
                }

                telecom -> client "СМС-уведомление"

            }
        }
    }

    views {

        systemContext bankSystem "Context" {
            include * employee_bank employee_cc client
            autolayout lr
        }

        container bankSystem "Container" {
            include * employee_bank employee_cc client
        }

        theme default

        styles {
            element "External" {
                background #999999
                color #ffffff
            }
            element "Database" {
                shape Cylinder
            }
            element "Browser" {
                shape WebBrowser
            }
            element "Desktop" {
                shape Window
            }
            element "Cache" {
                shape Diamond
                background #D1271A
                color #ffffff
            }
            element "Broker" {
                shape Pipe
                background #000000
                color #ffffff
            }
        }
    }
}
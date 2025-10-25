workspace {
    description "Банк Стандарт"

    model {

        group enterprise {

            client = person "Клиент" {
                tags "Person"
            }

            employee_bank = person "Сотрудник отделения" {
                tags "Person"
            }

            employee_cc = person "Сотрудник call-center" {
                tags "Person"
            }

            employee_cc_external = person "Сотрудник call-center партнера" {
                tags "Person"
            }

            call_center_external = element "Call center партнёра" "" "" "External"

            telecom = element "Телеком-оператор" "" "" "External"

            credit_bureau = element "Бюро кредитных историй" "" "" "External"

            bankSystem = softwareSystem "Банк Стандарт" {

                group "Сайт" {
                    site_server = container "Site server" {
                        technology "PHP, React"
                    }

                    site_database = container "Site DB" {
                        tags "Database"

                        technology "MySQL"

                        site_server -> this "Контент" "SQL"
                    }

                    client -> site_server "Просмотр маркетинговой информации" "HTTPS"
                    employee_bank -> site_server "Наполнение контента" "HTTPS"
                }

                group "Интернет-банк" {
                    internet_bank_server = container "IBank server" {
                        technology "ASP.NET MVC 4.5"
                    }

                    internet_bank_database = container "IBank DB" {
                        tags "Database"

                        technology "MySQL"

                        internet_bank_server -> this "Данные об операциях/счетах" "SQL"
                    }

                    client -> internet_bank_server "Оплата платежа" "HTTPS"
                    client -> internet_bank_server "Открытие дебетового счёта" "HTTPS"
                }

                group "АБС" {
                    abs_server = container "ABS server" {
                        technology "Delphi"
                    }

                    abs_database = container "ABS DB" {
                        tags "Database"

                        technology "Oracle"

                        abs_server -> this "Финансовые данные" "SQL"
                    }

                    employee_bank -> abs_server "Работа со счетами и бухгалтерией"
                    internet_bank_server -> abs_database "Запросы на управление счетами/платежами" "SQL"
                }

                group "Call center" {
                    call_center_server = container "Call-center server" {
                        technology "Java, React"
                    }

                    call_center_database = container "Call-center DB" {
                        tags "Database"

                        technology "PostgreSQL"

                        call_center_server -> this "Обращения/скрипты" "SQL"
                    }

                    employee_cc -> call_center_server "Работа с обращениями пользователей"
                    employee_cc_external -> call_center_external "Работа с обращениями пользователей"
                    call_center_external -> call_center_server "Обработка внешних обращений"
                }

                sms_gateway = container "СМС-шлюз телеком-оператора" {
                    internet_bank_server -> this "Код подтверждения"
                    abs_server -> this "Уведомление"

                    this -> telecom "Передача данных для отправки"
                }

                group "Система для обработки заявок на кредит" {
                    credit_server = container "Credit server" {
                        technology "Camunda"

                        employee_bank -> this "Работа с заявками"
                    }

                    credit_database = container "Credit DB" {
                        tags "Database"

                        technology "Oracle"

                        call_center_server -> this "Заявки" "SQL"
                    }
                }

                group "Система кредитного скоринга" {
                    scoring_server = container "Scoring server" {
                        technology "Flask"
                    }

                    scoring_database = container "Scoring DB" {
                        tags "Database"

                        technology "PostgreSQL"

                        scoring_server -> this "Рейтинг" "SQL"
                    }

                    scoring_server -> abs_server "Запрос данных клиента" "HTTP"
                    scoring_server -> credit_bureau "Запрос данных клиента" "HTTP"
                }
            }
        }
    }

    views {

        systemContext bankSystem "Context" {
            include * employee_cc_external
            autoLayout lr
        }

        container bankSystem "Container" {
            include * employee_cc_external
            autoLayout tb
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
        }
    }
}
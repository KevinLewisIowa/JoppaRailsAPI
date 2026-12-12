class Heater < ApplicationRecord
    validates :current_client_id, presence: true, if: -> { heater_status_id == 2 }

    has_one  :client_heater_interaction, class_name: "ClientHeaterInteraction",
                                         foreign_key: "heater_id",
                                         dependent: :destroy
                                         
    has_one  :route_instance_heater_interaction, class_name: "RouteInstanceHeaterInteraction",
                                         foreign_key: "heater_id",
                                         dependent: :destroy
                                         
    belongs_to :heater_status
                                    
    belongs_to :heater_type
end

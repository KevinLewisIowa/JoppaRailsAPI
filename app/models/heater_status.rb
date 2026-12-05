class HeaterStatus < ApplicationRecord
    has_one  :heater,                   class_name: "Heater",
                                        foreign_key: "heater_status_id",
                                        dependent: :destroy
end

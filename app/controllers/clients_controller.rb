class ClientsController < ApplicationController
  before_action :set_client, only: [:show, :update, :destroy]
  before_action :authorize_admin!, only: [:updateInactiveClients]

  # GET /clients
  def index
    @clients = Client.all

    render json: @clients
  end

  # GET /clients/1
  def show
    render json: @client
  end

  # POST /clients
  def create
    @client = Client.new(client_params)
    @client.previous_camp_id = 0

    if @client.save
      render json: @client, status: :created, location: @client
    else
      render json: @client.errors, status: :unprocessable_entity
    end
  end
  
  # GET /clientLikes?clientId={id}
  def getClientLikes
    likes = []
    ClientLike.where(client_id: params[:clientId]).find_each do |like|
      likes.push(like)
    end
    @likes = likes
    
    render json: @likes
  end
  
  def getNewClients
    twoWeeksAgo = Date.today - 14
    clients = []
    Client.where('created_at > ?', twoWeeksAgo).find_each do |client|
      clients.push(client)
    end
    @clients = clients
    render json: @clients
  end
  
  #GET /getClientBatches
  def getClientBatches
    clients = []
    Client.find_each do |client|
      clients.push(client)
    end
    @clients = clients
    
    render json: @clients
  end
  
  # GET /getClientDislikes?clientId={id}
  def getClientDislikes
    client_dislikes = []
    ClientDislike.where(client_id: params[:clientId]).find_each do |dislike|
      client_dislikes.push(dislike)
    end
    @dislikes = client_dislikes
    
    render json: @dislikes
  end
  
  # GET /getClientGoals?clientId={id}
  def getClientGoals
    client_goals = []
    GoalsAndNextStep.where(client_id: params[:clientId]).find_each do |goal|
      client_goals.push(goal)
    end
    @goals = client_goals
    
    render json: @goals
  end
  
  # GET /getClientsByBirthMonth?monthInt={id}
  def getClientsByBirthMonth
    clients = []
    Client.where("EXTRACT(MONTH FROM birth_date) = ?", params[:monthInt]).find_each do |client|
      clients.push(client)
    end
    @clients = clients
    
    render json: @clients
  end
  
  # GET /getClientPrayerRequests?clientId={id}
  def getClientPrayerRequests
    requests = []
    PrayerRequestAndNeed.where(client_id: params[:clientId]).find_each do |request|
      requests.push(request)
    end
    @requests = requests
    render json: @requests
  end
  
  # GET /getClientRequestedItem?clientId={id}
  def getClientRequestedItem
    items = []
    RequestedItem.where("client_id = ?", params[:clientId]).find_each do |item|
      items.push(item)
    end
    @items = items
    
    render json: @items
  end
  
  # GET /getClientPets?clientId={id}
  def getClientPets
    pets = []
    ClientPet.where("client_id = ?", params[:clientId]).find_each do |pet|
      pets.push(pet)
    end
    @pets = pets
    render json: @pets
  end
  
  # GET /getClientIncomes?clientId={id}
  def getClientIncomes
    incomes = []
    ClientIncome.where("client_id = ?", params[:clientId]).find_each do |income|
      incomes.push(income)
    end
    @incomes = incomes
    render json: @incomes
  end
  
  # GET /getClientNextOfKins?clientId={id}
  def getClientNextOfKins
    next_of_kins = []
    ClientNextOfKin.where("client_id = ?", params[:clientId]).find_each do |next_of_kin|
      next_of_kins.push(next_of_kin)
    end
    @next_of_kins = next_of_kins
    render json: @next_of_kins
  end
  
  # GET /getFriendsForClient/clientId={id}
  def getFriendsForClient
    friends = []
    ClientCircleOfFriend.where("client_id = ?", params[:clientId]).find_each do |friend|
      friends.push(friend)
    end
    @friends = friends
    render json: @friends
  end
  
  # GET /getClientReferrals?clientId={id}
  def getClientReferrals
    referrals = []
    ClientReferral.where('client_id = ?', params[:clientId]).find_each do |referral|
      referrals.push(referral)
    end
    @client_referrals = referrals
    render json: @client_referrals
  end
  
  # GET /getHousehold?householdId={id}
  def getHousehold
    clients = []
    Client.where("household_id = ?", params[:householdId]).find_each do |client|
      clients.push(client)
    end
    @householdClients = clients
    
    render json: @householdClients
  end

  # PATCH/PUT /clients/1
  def update
    @client.touch
    if @client.update(client_params)
      render json: @client
    else
      render json: @client.errors, status: :unprocessable_entity
    end
  end

  # DELETE /clients/1
  def destroy
    @client.destroy
  end
  
  # GET /getClientsByName?name={name}
  def getClientsByName
    #Add comment for heroku stack upgrade
    @clientName = params[:name];
    client_list = [];
    if @clientName == 'ALLCLIENTS'
      #Client.joins('LEFT JOIN location_camps as lc on lc.id = current_camp_id LEFT JOIN routes r ON lc.route_id = r.id LEFT JOIN client_pets cp ON cp.client_id = clients.id').order('r.name', :status).select('clients.*, concat(clients.first_name, \' \', clients.last_name) as full_name, array_to_string(array_agg(pet_type), \', \') as "Pets", r.name as route_name, lc.id as camp_id, lc.name as camp_name').group('clients.id, r.name, lc.id, lc.name').find_each do |client|
      client_list = []
      Client.joins('LEFT JOIN location_camps as lc on lc.id = current_camp_id')
            .joins('LEFT JOIN routes r ON lc.route_id = r.id')
            .joins('LEFT JOIN client_pets cp ON cp.client_id = clients.id')
            .order('r.name', :status)
            .select('clients.id, (client_picture IS NOT NULL AND client_picture != \'\') AS has_picture, clients.phone, clients.birth_date, clients.first_name, clients.middle_name, clients.preferred_name, clients.last_name, concat(clients.first_name, \' \', clients.last_name) as full_name, clients.status, clients.latitude, clients.longitude, clients.highest_level_education, clients.what_brought_to_des_moines, clients.city_before_homelessness, clients.state_before_homelessness, clients.diagnosed_mental_physical_disability, clients.last_interaction_date, clients.household_id, clients.household_relationship_type, clients.is_veteran, clients.is_aftercare, clients.gender, clients.current_camp_id, clients.boot_size, clients.shoe_size, clients.admin_notes, clients.joppa_apartment_number, array_to_string(array_agg(pet_type), \', \') as "Pets", r.name as route_name, lc.id as camp_id, lc.name as camp_name, clients.created_at, clients.race, clients.ethnicity, clients.email')
            .group('clients.id, r.name, lc.id, lc.name')
            .find_in_batches(batch_size: 500) do |batch|
              batch.each do |client|
                client_list.push(client)
              end
            end
    else
      #Client.joins('LEFT JOIN location_camps as lc on lc.id = current_camp_id LEFT JOIN routes r ON lc.route_id = r.id LEFT JOIN client_pets cp ON cp.client_id = clients.id').where('preferred_name ILIKE ? or first_name ILIKE ? or last_name ILIKE ? or concat(first_name, \' \', last_name) ILIKE ?', '%' + @clientName + '%', '%' + @clientName + '%', '%' + @clientName + '%', '%' + @clientName + '%').order('r.name', :status).select('clients.*, concat(clients.first_name, \' \', clients.last_name) as full_name, array_to_string(array_agg(pet_type), \', \') as "Pets", r.name as route_name, lc.id as camp_id, lc.name as camp_name, (concat(first_name,concat(' ' last_name)))').group('clients.id, r.name, lc.id, lc.name').find_each do |client|  
      #Client.joins('JOIN location_camps as lc on lc.id = current_camp_id')
      #.joins('JOIN routes r ON lc.route_id = r.id')
      #.joins('JOIN client_pets cp ON cp.client_id = clients.id')
      #.where('preferred_name ILIKE ? or first_name ILIKE ? or last_name ILIKE ? or concat(first_name, \' \', last_name) ILIKE ?', '%' + @clientName + '%', '%' + @clientName + '%', '%' + @clientName + '%', '%' + @clientName + '%')
      #.order('r.name', :status)
      #.select('clients.id, clients.phone, clients.birth_date, clients.first_name, clients.preferred_name, clients.last_name, concat(clients.first_name, \' \', clients.last_name) as full_name, clients.status, clients.latitude, clients.longitude, clients.highest_level_education, clients.what_brought_to_des_moines, clients.city_before_homelessness, clients.state_before_homelessness, clients.diagnosed_mental_physical_disability, clients.last_interaction_date, clients.household_id, clients.household_relationship_type, clients.is_veteran, clients.is_aftercare, clients.gender, clients.current_camp_id, clients.boot_size, clients.shoe_size, clients.admin_notes, clients.joppa_apartment_number, array_to_string(array_agg(pet_type), \', \') as "Pets", r.name as route_name, lc.id as camp_id, lc.name as camp_name, clients.created_at, clients.race, clients.ethnicity, clients.email, (concat(first_name,concat(' ' last_name)))')
      #.group('clients.id, r.name, lc.id, lc.name')
      #.find_each(batch_size:500) do |client|
      #  client_list.push(client)
      #end
      
      client_list = []
      Client.joins('LEFT JOIN location_camps as lc on lc.id = current_camp_id')
            .joins('LEFT JOIN routes r ON lc.route_id = r.id')
            .joins('LEFT JOIN client_pets cp ON cp.client_id = clients.id')
            .where('preferred_name ILIKE ? OR first_name ILIKE ? OR middle_name ILIKE ? OR last_name ILIKE ? OR concat(first_name, \' \', last_name) ILIKE ? OR concat(first_name, \' \', middle_name, \' \', last_name) ILIKE ?',*["%#{@clientName}%"] * 6)
            .order('r.name', :status)
            .select('clients.id, (client_picture IS NOT NULL AND client_picture != \'\') AS has_picture, clients.phone, clients.birth_date, clients.first_name, clients.middle_name, clients.preferred_name, clients.last_name, concat(clients.first_name, \' \', clients.last_name) as full_name, clients.client_picture, clients.status, clients.latitude, clients.longitude, clients.highest_level_education, clients.what_brought_to_des_moines, clients.city_before_homelessness, clients.state_before_homelessness, clients.diagnosed_mental_physical_disability, clients.last_interaction_date, clients.household_id, clients.household_relationship_type, clients.is_veteran, clients.is_aftercare, clients.gender, clients.current_camp_id, clients.boot_size, clients.shoe_size, clients.admin_notes, clients.joppa_apartment_number, array_to_string(array_agg(pet_type), \', \') as "Pets", r.name as route_name, lc.id as camp_id, lc.name as camp_name, clients.created_at, clients.race, clients.ethnicity, clients.email')
            .group('clients.id, r.name, lc.id, lc.name')
            .find_in_batches(batch_size: 500) do |batch|
              batch.each do |client|
                client_list.push(client)
              end
            end
    end
    @clientList = client_list
    
    render json: @clientList
  end

  # GET /getPaginatedClients?page=1&page_size=50&query=
  def getPaginatedClients
    page = [params[:page].to_i, 1].max
    requested_page_size = params[:page_size].to_i
    page_size = (1..100).cover?(requested_page_size) ? requested_page_size : 50
    query = params[:query].to_s.strip

    clients = Client.joins('LEFT JOIN location_camps lc ON lc.id = clients.current_camp_id')
                    .joins('LEFT JOIN routes r ON r.id = lc.route_id')

    unless query.blank?
      search_term = "%#{query}%"
      search_conditions = [
        "concat_ws(' ', clients.first_name, clients.middle_name, clients.last_name) ILIKE :term",
        "concat_ws(' ', clients.first_name, clients.last_name) ILIKE :term",
        "concat_ws(' ', clients.preferred_name, clients.last_name) ILIKE :term",
        "COALESCE(clients.phone, '') ILIKE :term",
        "COALESCE(clients.birth_date::text, '') ILIKE :term",
        "COALESCE(clients.status, '') ILIKE :term",
        "COALESCE(clients.last_interaction_date::text, '') ILIKE :term",
        "COALESCE(lc.name, '') ILIKE :term",
        "COALESCE(r.name, '') ILIKE :term",
        "CAST(clients.id AS text) ILIKE :term"
      ]
      search_params = { term: search_term }
      phone_digits = query.gsub(/\D/, '')
      unless phone_digits.empty?
        search_conditions << "REGEXP_REPLACE(COALESCE(clients.phone, ''), '[^0-9]', '', 'g') ILIKE :phone_term"
        search_params[:phone_term] = "%#{phone_digits}%"
      end
      clients = clients.where(search_conditions.join(' OR '), search_params)
    end

    total = clients.distinct.count('clients.id')
    sort_columns = {
      'id' => 'clients.id',
      'first_name' => 'clients.first_name',
      'middle_name' => 'clients.middle_name',
      'last_name' => 'clients.last_name',
      'preferred_name' => 'clients.preferred_name',
      'phone' => 'clients.phone',
      'birth_date' => 'clients.birth_date',
      'route_name' => 'r.name',
      'camp_name' => 'lc.name',
      'status' => 'clients.status',
      'household_id' => 'clients.household_id',
      'updated_at' => 'clients.last_interaction_date'
    }
    sort_column = sort_columns.fetch(params[:sort_by], 'clients.last_interaction_date')
    sort_direction = params[:sort_direction] == 'asc' ? 'ASC' : 'DESC'
    attention_note = <<~SQL.squish
      (
        BTRIM(COALESCE(clients.admin_notes, '')) <> '' OR EXISTS (
          SELECT 1 FROM client_notes
          WHERE client_notes.client_id = clients.id
            AND client_notes.source IN ('PINNED NOTE', 'WARNING', 'RESOURCE CENTER ALERT')
        )
      ) AS has_attention_note
    SQL

    client_page = clients
                   .select(
                     "clients.id, " \
                     "(COALESCE(clients.client_picture, '') <> '') AS has_picture, " \
                     "clients.phone, clients.birth_date, clients.first_name, clients.middle_name, " \
                     "clients.preferred_name, clients.last_name, clients.status, " \
                     "clients.last_interaction_date, clients.household_id, clients.admin_notes, " \
                     "clients.race, clients.ethnicity, lc.name AS camp_name, r.name AS route_name, " \
                     "#{attention_note}, " \
                     "(EXISTS (SELECT 1 FROM heaters WHERE heaters.current_client_id = clients.id AND heaters.heater_status_id = 2) " \
                     "OR EXISTS (SELECT 1 FROM client_tank_interactions WHERE client_tank_interactions.client_id = clients.id AND client_tank_interactions.status_id = 2) " \
                     "OR EXISTS (SELECT 1 FROM client_hose_interactions WHERE client_hose_interactions.client_id = clients.id AND client_hose_interactions.heater_status_id = 2)) AS has_heating_equipment"
                   )
                   .order(Arel.sql("#{sort_column} #{sort_direction} NULLS LAST, clients.id ASC"))
                   .limit(page_size)
                   .offset((page - 1) * page_size)

    render json: { clients: client_page, total: total }
  end
  
  def getClientsNewToCamps
    @clients = Client.where('current_camp_id <> previous_camp_id AND previous_camp_id <> 0 AND current_camp_id <> 0')
    
    render json: @clients
  end

  # POST /updateInactiveClients?inactivityLimit=30
  def updateInactiveClients
    inactivity_limit = params.fetch(:inactivityLimit, 30).to_i
    unless (1..3650).cover?(inactivity_limit)
      return render json: { message: 'inactivityLimit must be between 1 and 3650' }, status: :unprocessable_entity
    end

    cutoff = Time.current - inactivity_limit.days
    inactive_clients = Client.where(status: 'Active')
                             .where('(is_aftercare IS NULL OR is_aftercare = FALSE)')
                             .where('(current_camp_id IS NULL OR current_camp_id <> ?)', 449)
                             .where('last_interaction_date IS NULL OR last_interaction_date < ?', cutoff)
    updated_count = inactive_clients.update_all(
      status: 'Inactive',
      current_camp_id: 0,
      updated_at: Time.current
    )

    render json: { updated_count: updated_count }
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_client
      @client = Client.find(params[:id])
    end

    # Only allow a trusted parameter "white list" through.
    def client_params
      params.require(:client).permit(:first_name, :last_name, :preferred_name, :is_veteran, :deceased, :inactive, :inactive_description, :current_camp_id,
                              :previous_camp_id, :birth_date, :is_aftercare, :shoe_size, :boot_size, :number_meals, :phone, :joppa_apartment_number, :status, :gender,
                              :last_interaction_date, :admin_notes, :number_tanks, :number_hoses, :household_id, :first_time_homeless, :date_became_homeless, :homeless_reason, :due_to_covid,
                              :household_relationship_type, :client_picture, :race, :ethnicity, :latitude, :longitude, :diagnosed_mental_physical_disability, :highest_level_education,
                              :city_before_homelessness, :state_before_homelessness, :what_brought_to_des_moines, :hometown, :city_grew_up_in, :family_currently_lives_in, :email, :middle_name, :needs_translation, :translation_language)
    end
end

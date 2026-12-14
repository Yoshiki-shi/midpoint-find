class MeetingEventsController < ApplicationController
  before_action :require_login
  before_action :set_meeting_event, only: %i[show destroy]

  def new
    @meeting_event = MeetingEvent.new
    my_name = current_user.try(:name).presence || "幹事（あなた）"
    my_station = current_user.respond_to?(:nearest_station_name) ? current_user.nearest_station_name.to_s.sub(/駅\z/, "") : ""

    @meeting_event.meeting_participants.build(name: my_name, station_name: my_station)
    @meeting_event.meeting_participants.build

    @recent_meeting_events = current_user.meeting_events
                                         .includes(:meeting_participants)
                                         .order(created_at: :desc)
                                         .limit(10)
  end

  def create
    @meeting_event = current_user.meeting_events.build(meeting_event_params)
    assign_scheduled_at_from_parts

    if @meeting_event.meeting_participants.reject(&:marked_for_destruction?).size > 9
      @meeting_event.errors.add(:base, "参加者は最大9名までです")
    end

    if @meeting_event.errors.empty? && @meeting_event.valid?
      points = @meeting_event.meeting_participants.reject(&:marked_for_destruction?).map do |p|
        { name: p.name, station_name: p.station_name, lat: p.lat, lng: p.lng }
      end
      calc = MidpointCalculatorService.calculate(points)

      if calc
        @meeting_event.midpoint_station_name = calc[:station_name]
        @meeting_event.midpoint_line_name = calc[:line_name]
        @meeting_event.midpoint_lat = calc[:lat] if @meeting_event.respond_to?(:midpoint_lat=)
        @meeting_event.midpoint_lng = calc[:lng] if @meeting_event.respond_to?(:midpoint_lng=)

        if @meeting_event.save
          redirect_to @meeting_event, notice: "ちょうどいい駅とお店をまとめました"
          return
        end
      else
        @meeting_event.errors.add(:base, "出発駅を正しく認識できませんでした。駅名を確認してください")
      end
    end

    @recent_meeting_events = current_user.meeting_events
                                         .includes(:meeting_participants)
                                         .order(created_at: :desc)
                                         .limit(10)
    while @meeting_event.meeting_participants.size < 2
      @meeting_event.meeting_participants.build
    end
    render :new, status: :unprocessable_content
  end

  def show
    @restaurants = if defined?(PlaceSearchService)
      PlaceSearchService.fetch_restaurants(
        lat: (@meeting_event.respond_to?(:midpoint_lat) ? @meeting_event.midpoint_lat : nil),
        lng: (@meeting_event.respond_to?(:midpoint_lng) ? @meeting_event.midpoint_lng : nil),
        station_name: @meeting_event.midpoint_station_name
      )
    else
      []
    end
    @restaurants = Array(@restaurants)
  rescue StandardError => e
    Rails.logger.warn("[MeetingEventsController#show] PlaceSearchService failed: #{e.message}")
    @restaurants = []
  end

  def destroy
    @meeting_event.destroy
    redirect_to new_meeting_event_path, notice: "集まりを削除しました", status: :see_other
  end

  private

  def set_meeting_event
    @meeting_event = current_user.meeting_events.includes(:meeting_participants).find(params[:id])
  end

  def assign_scheduled_at_from_parts
    date_str = params.dig(:meeting_event, :scheduled_date).to_s.strip
    time_str = params.dig(:meeting_event, :scheduled_time).to_s.strip
    hour_str = params.dig(:meeting_event, :scheduled_hour).to_s.strip
    minute_str = params.dig(:meeting_event, :scheduled_minute).to_s.strip

    return if date_str.blank?

    if time_str.match?(/\A\d{2}:\d{2}\z/)
      @meeting_event.scheduled_at = Time.zone.parse("#{date_str} #{time_str}")
    elsif hour_str.present?
      min = minute_str.present? ? minute_str : "00"
      @meeting_event.scheduled_at = Time.zone.parse("#{date_str} #{hour_str.rjust(2, '0')}:#{min.rjust(2, '0')}")
    end
  rescue ArgumentError
    @meeting_event.errors.add(:scheduled_at, "の形式が正しくありません")
  end

  def meeting_event_params
    params.require(:meeting_event).permit(
      :title,
      :scheduled_at,
      :note,
      meeting_participants_attributes: %i[id name station_name _destroy]
    )
  end
end

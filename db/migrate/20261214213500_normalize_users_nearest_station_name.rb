class NormalizeUsersNearestStationName < ActiveRecord::Migration[7.1]
  def up
    execute <<~SQL.squish
      UPDATE users
      SET nearest_station_name = REGEXP_REPLACE(TRIM(nearest_station_name), '駅$', '')
      WHERE nearest_station_name IS NOT NULL
        AND nearest_station_name <> ''
        AND nearest_station_name LIKE '%駅'
    SQL
  end

  def down
    # 不可逆な文字列正規化のため何もしない
  end
end

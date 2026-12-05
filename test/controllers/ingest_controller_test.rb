require "test_helper"

class IngestControllerTest < ActionDispatch::IntegrationTest
  CSV_HEADER = '"Customer Id","First Name","Last Name","Email Address","Membership Name","First Of This Membership","Purchase Date","Start Date","Expiry Date"'
  TOKEN = "test-ingest-token"

  setup do
    @original_token = ENV["INGEST_TOKEN"]
    ENV["INGEST_TOKEN"] = TOKEN
  end

  teardown { ENV["INGEST_TOKEN"] = @original_token }

  def csv(*rows)
    ([CSV_HEADER] + rows).join("\n") + "\n"
  end

  def ingest(body, token: TOKEN)
    put ingest_purchase_members_path, params: body,
        headers: { "Content-Type" => "text/csv", "X-Membership-Ingest-Token" => token }
  end

  test "rejects requests without the ingest token" do
    assert_no_difference -> { PurchaseIngestItem.count } do
      ingest csv('"C2001","Zoe","Zed","zoe@example.com","CUADC Ordinary Membership","TRUE","2026-11-01 10:00:00","2026-11-01 00:00:00",""'), token: "wrong"
    end
    assert_response :forbidden
  end

  test "imports purchases from a Spektrix CSV export" do
    body = csv(
      '"C2001","Zoe","Zed","zoe@example.com","CUADC Ordinary Membership","TRUE","2026-11-01 10:00:00","2026-11-01 00:00:00",""',
      '"C2002","Yan","Yu","yan@example.com","CUADC Associate Membership","FALSE","2026-11-02 11:30:00","2026-11-02 00:00:00",""'
    )
    assert_difference -> { PurchaseIngestItem.count }, 2 do
      ingest body
    end
    assert_response :no_content

    zoe = PurchaseIngestItem.find_by!(cid: "C2001")
    assert_equal "Zoe Zed", zoe.name
    assert_equal "Ordinary Membership", zoe.mtype
    assert zoe.first
    assert_not PurchaseIngestItem.find_by!(cid: "C2002").first
  end

  test "ignores purchases that have already been imported" do
    row = '"C2001","Zoe","Zed","zoe@example.com","CUADC Ordinary Membership","TRUE","2026-11-01 10:00:00","2026-11-01 00:00:00",""'
    ingest csv(row)
    assert_no_difference -> { PurchaseIngestItem.count } do
      ingest csv(row)
    end
  end

  test "handles a byte order mark at the start of the file" do
    body = "\xEF\xBB\xBF" + csv('"C2003","Xi","Xu","xi@example.com","CUADC Ordinary Membership","TRUE","2026-11-03 09:00:00","2026-11-03 00:00:00",""')
    assert_difference -> { PurchaseIngestItem.count }, 1 do
      ingest body
    end
    assert PurchaseIngestItem.exists?(cid: "C2003")
  end
end

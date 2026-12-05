module PaperTrailTestHelper
  # Temporarily enables PaperTrail for the duration of the block.
  def with_versioning
    was_enabled = PaperTrail.enabled?
    PaperTrail.enabled = true
    yield
  ensure
    PaperTrail.enabled = was_enabled
  end
end

require "rails_helper"

RSpec.describe CreatePostApiJob, type: :job do
  let(:author) { create(:author) }
  let(:book) { create(:book, author: author) }
  let(:client) { instance_double(JsonPlaceholder::PostClient) }

  it "delegates the external request to the integration client" do
    allow(JsonPlaceholder::PostClient).to receive(:new).and_return(client)
    expect(client).to receive(:create_for).with(book)

    described_class.perform_now(book.id)
  end

  it "discards the job when the book no longer exists" do
    expect do
      described_class.perform_now(-1)
    end.not_to raise_error
  end
end

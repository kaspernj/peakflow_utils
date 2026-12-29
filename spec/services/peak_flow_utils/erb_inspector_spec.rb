require "rails_helper"
require "tmpdir"

describe PeakFlowUtils::ErbInspector do
  let(:erb_inspector) do
    PeakFlowUtils::ErbInspector.new(
      dirs: [Rails.root.to_s]
    )
  end

  let(:files) { erb_inspector.files.to_a }
  let(:file_paths) { files.map(&:file_path) }

  describe "#files" do
    it "returns each supported file once and ignores unrelated files" do
      Dir.mktmpdir do |dir|
        Dir.mkdir(File.join(dir, "nested"))
        %w[example.rb nested/view.html.erb nested/notes.txt].each do |name|
          File.write(File.join(dir, name), "")
        end

        inspector = described_class.new(dirs: [dir])
        expect(inspector.files.map(&:file_path)).to contain_exactly("example.rb", "nested/view.html.erb")
      end
    end

    it "finds haml-files" do
      expect(file_paths).to include "app/views/users/index.html.haml"
    end

    it "finds js-files" do
      expect(file_paths).to include "app/assets/javascripts/translations.js"
    end

    it "finds erb-files" do
      expect(file_paths).to include "app/views/users/show.html.erb"
    end
  end
end

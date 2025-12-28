class MermaidController < ApplicationController
  def index
    @groups = MermaidExamples.groups
  end
end

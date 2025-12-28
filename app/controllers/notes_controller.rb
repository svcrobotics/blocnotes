class NotesController < ApplicationController
  before_action :set_note, only: %i[show edit update destroy]

  def index
    @q   = params[:q].to_s.strip.presence
    @tag = params[:tag].to_s.strip.presence

    @notes = Note.order(updated_at: :desc)

    if @tag
      @notes = @notes.joins(:tags).where(tags: { slug: @tag }).distinct
    end

    if @q
      like = "%#{@q.downcase}%"
      @notes = @notes.where(
        "lower(title) LIKE ? OR lower(body_md) LIKE ?",
        like, like
      )
    end
  end

  def show
  end

  def new
    @note = Note.new(status: :draft)
  end

  def create
    @note = Note.new(note_params)
    if @note.save
      redirect_to @note, notice: "Note créée."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @note.update(note_params)
      redirect_to @note, notice: "Note mise à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @note.destroy
    redirect_to notes_path, notice: "Note supprimée."
  end

  private

  def set_note
    @note = Note.find(params[:id])
  end

  def note_params
    params.require(:note).permit(:title, :body_md, :status, :tags_csv)
  end
end

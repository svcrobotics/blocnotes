class ProjectsController < ApplicationController
  before_action :set_project, only: %i[show edit update destroy]

  def index
    @projects = Project.order(updated_at: :desc)
  end

  def show
    @tasks_todo  = @project.tasks.where(status: :todo).ordered
    @tasks_doing = @project.tasks.where(status: :doing).ordered
    @tasks_done  = @project.tasks.where(status: :done).ordered
  end

  def new
    @project = Project.new(status: :active)
  end

  def create
    @project = Project.new(project_params)
    if @project.save
      redirect_to @project, notice: "Projet créé."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @project.update(project_params)
      redirect_to @project, notice: "Projet mis à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @project.destroy
    redirect_to projects_path, notice: "Projet supprimé."
  end

  def gantt
    @project = Project.find(params[:id])

    tasks = @project.tasks.order(:status, :position, :due_on, :created_at)

    # On garde les tâches qui ont au moins un début ou une fin (sinon on les ignore)
    @tasks = tasks.select { |t| t.start_on.present? || t.due_on.present? }

    # Fenêtre de temps
    min_date = @tasks.map { |t| (t.start_on || t.due_on) }.compact.min
    max_date = @tasks.map { |t| (t.due_on || t.start_on) }.compact.max

    # fallback si aucune date : on affiche 30 jours autour d'aujourd'hui
    min_date ||= Date.current
    max_date ||= Date.current + 30

    # On force une fenêtre minimum de 14 jours pour que ça soit lisible
    if (max_date - min_date).to_i < 14
      max_date = min_date + 14
    end

    @range_start = min_date
    @range_end   = max_date
    @range_days  = (@range_end - @range_start).to_i + 1

    @today = Date.current
    @today_offset = ((@today - @range_start).to_i).clamp(0, @range_days - 1)
    @today_pct = (@today_offset.fdiv(@range_days) * 100.0)
    @day_width_px = 24
  end

  private

  def set_project
    @project = Project.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description_md, :status)
  end
end

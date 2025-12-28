class TasksController < ApplicationController
  before_action :set_project
  before_action :set_task, only: %i[edit update destroy]

  def new
    @task = @project.tasks.new(status: :todo, priority: :medium, progress: 0)
  end

  def create
    @task = @project.tasks.new(task_params)
    if @task.save
      redirect_to project_path(@project), notice: "Tâche créée."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @task.update(task_params)
      redirect_to project_path(@project), notice: "Tâche mise à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @task.destroy
    redirect_to project_path(@project), notice: "Tâche supprimée."
  end

  def start
    @task = @project.tasks.find(params[:id])
    @task.status = :doing
    @task.progress = [@task.progress.to_i, 10].max # démarre à 10% si 0
    @task.start_on ||= Date.current
    @task.save!
    redirect_to project_path(@project), notice: "Tâche passée en Doing."
  end

  def finish
    @task = @project.tasks.find(params[:id])
    @task.status = :done
    @task.progress = 100
    @task.due_on ||= Date.current
    @task.save!
    redirect_to project_path(@project), notice: "Tâche terminée ✅"
  end

  def reopen
    @task = @project.tasks.find(params[:id])
    @task.status = :todo
    @task.progress = 0
    @task.save!
    redirect_to project_path(@project), notice: "Tâche réouverte."
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_task
    @task = @project.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description_md, :status, :priority, :start_on, :due_on, :progress, :position)
  end
end

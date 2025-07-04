class Api::V1::StudentsController < ApplicationController
    before_action :set_student, only: [:show, :update, :destroy]
    
def show
    @student = Student.find(params[:id])
    render json: @student.as_json.merge({
      filename_url: @student.filename.attached? ? url_for(@student.filename) : nil
    })
end

def index
    @students = Student.all
    render json: @students.map { |student|
      student.as_json.merge({
        filename_url: student.filename.attached? ? url_for(student.filename) : nil
      })
    }
end

    def create
    @student = Student.new(student_params)
    if params[:student] && params[:student][:filename].present?
        @student.filename.attach(params[:student][:filename])
    else
        render json: { error: 'Filename is required' }, status: :unprocessable_entity
        return
    end
    if @student.save
        render json: @student, status: :created
    else
        render json: @student.errors, status: :unprocessable_entity
    end
end

    def update
        @student = Student.find(params[:id])
        if params[:student][:filename].present?
            @student.filename.attach(params[:student][:filename])
        end
        if @student.update(student_params)
            render json: @student
        else
            render json: @student.errors, status: :unprocessable_entity
        end
    end

    def destroy
        @student = Student.find(params[:id])
        @student.destroy
        head :no_content
    end

    private

    def set_student
        @student = Student.find(params[:id])
    end

  def student_params
    params.require(:student).permit(:firstname, :lastname)
end


end

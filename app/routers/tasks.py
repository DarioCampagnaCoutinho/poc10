from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import select

from app.models import Task
from app.schemas import TaskCreate, TaskOut, TaskUpdate
from app.security import DB, CurrentUser

router = APIRouter(prefix="/tasks", tags=["tasks"])


def get_own_task(task_id: int, user: CurrentUser, db: DB) -> Task:
    task = db.scalar(select(Task).where(Task.id == task_id, Task.user_id == user.id))
    if task is None:
        raise HTTPException(status.HTTP_404_NOT_FOUND, "Tarefa não encontrada")
    return task


OwnTask = Annotated[Task, Depends(get_own_task)]


@router.post("", response_model=TaskOut, status_code=status.HTTP_201_CREATED)
def create_task(body: TaskCreate, user: CurrentUser, db: DB):
    task = Task(**body.model_dump(), user_id=user.id)
    db.add(task)
    db.commit()
    return task


@router.get("", response_model=list[TaskOut])
def list_tasks(
    user: CurrentUser,
    db: DB,
    limit: Annotated[int, Query(ge=1, le=100)] = 50,
    offset: Annotated[int, Query(ge=0)] = 0,
):
    return db.scalars(
        select(Task)
        .where(Task.user_id == user.id)
        .order_by(Task.id.desc())
        .limit(limit)
        .offset(offset)
    ).all()


@router.get("/{task_id}", response_model=TaskOut)
def get_task(task: OwnTask):
    return task


@router.patch("/{task_id}", response_model=TaskOut)
def update_task(body: TaskUpdate, task: OwnTask, db: DB):
    for field, value in body.model_dump(exclude_unset=True).items():
        setattr(task, field, value)
    db.commit()
    return task


@router.delete("/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(task: OwnTask, db: DB) -> None:
    db.delete(task)
    db.commit()

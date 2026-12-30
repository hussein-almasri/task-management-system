<?php

namespace App\Services;

use App\Models\Notification;
use App\Models\Role;
use App\Models\Task;
use App\Models\User;
use Illuminate\Database\Eloquent\Builder;

class NotificationService
{
    public function notifyRecipients(
        Task $task,
        int $actorId,
        array $recipientIds,
        string $type,
        string $title,
        string $message,
    ): void {
        $recipientIds = array_values(array_unique(array_map('intval', $recipientIds)));

        foreach ($recipientIds as $recipientId) {
            if ($recipientId === $actorId) {
                continue;
            }

            Notification::query()->create([
                'user_id' => $recipientId,
                'task_id' => $task->id,
                'type' => $type,
                'title' => $title,
                'message' => $message,
                'is_read' => false,
                'created_at' => now(),
            ]);
        }
    }

    /**
     * Recipient ids of every department manager responsible for the task's
     * department. Managers supervise all tasks of their department
     * (see TaskAccess), so they are interested in its activity.
     *
     * @return array<int>
     */
    public function departmentManagerRecipientIds(Task $task): array
    {
        if ($task->department_id === null) {
            return [];
        }

        return User::query()
            ->where('department_id', $task->department_id)
            ->whereHas(
                'role',
                fn (Builder $query) => $query->where('name', Role::DEPARTMENT_MANAGER),
            )
            ->pluck('id')
            ->map(fn ($id) => (int) $id)
            ->all();
    }
}

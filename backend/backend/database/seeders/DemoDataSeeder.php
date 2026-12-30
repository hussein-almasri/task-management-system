<?php

namespace Database\Seeders;

use App\Models\Department;
use App\Models\Role;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class DemoDataSeeder extends Seeder
{
    public function run(): void
    {
        DB::transaction(function () {

            // 1. Get existing roles
            $roles = [];

            foreach (['admin', 'department_manager', 'employee'] as $name) {
                $roles[$name] = Role::where('name', $name)
                    ->firstOrFail()
                    ->id;
            }

            // 2. Get existing departments
            $departments = [
                'IT' => Department::where('name', 'It')->firstOrFail()->id,
                'HR' => Department::where('name', 'HR')->firstOrFail()->id,
                'Finance' => Department::where('name', 'Finance')->firstOrFail()->id,
                'Marketing' => Department::where('name', 'Marketing')->firstOrFail()->id,
            ];

            // 3. Existing HR manager
            $managers = [
                'HR' => 2,
            ];

            // 4. Create three additional managers
            $managerData = [
                'IT' => ['IT Manager', 'manager.it@demo.local'],
                'Finance' => ['Finance Manager', 'manager.finance@demo.local'],
                'Marketing' => ['Marketing Manager', 'manager.marketing@demo.local'],
            ];

            foreach ($managerData as $department => [$name, $email]) {

                $user = User::firstOrCreate(
                    ['email' => $email],
                    [
                        'name' => $name,
                        'password' => Hash::make('Demo@12345'),
                        'status' => 'active',
                        'role_id' => $roles['department_manager'],
                        'department_id' => $departments[$department],
                    ]
                );

                $managers[$department] = $user->id;
            }

            // 5. Create two employees in each department
            $employees = [];

            foreach ($departments as $department => $departmentId) {

                for ($i = 1; $i <= 2; $i++) {

                    $email = strtolower($department) . ".employee{$i}@demo.local";

                    $user = User::firstOrCreate(
                        ['email' => $email],
                        [
                            'name' => "{$department} Employee {$i}",
                            'password' => Hash::make('Demo@12345'),
                            'status' => 'active',
                            'role_id' => $roles['employee'],
                            'department_id' => $departmentId,
                        ]
                    );

                    $employees[$department][] = $user->id;
                }
            }

            // 6. Demo tasks
            $taskData = [
                ['IT', 'Upgrade company computers', 'Prepare and upgrade office computers.', 'high', 'in_progress'],
                ['IT', 'Review network security', 'Review network access and security policies.', 'urgent', 'pending'],
                ['IT', 'Update internal software', 'Install the latest approved software updates.', 'medium', 'completed'],
                ['IT', 'Prepare backup plan', 'Document the system backup and recovery plan.', 'high', 'pending'],
                ['IT', 'Fix employee portal', 'Investigate and resolve portal issues.', 'medium', 'in_progress'],

                ['HR', 'Prepare onboarding plan', 'Prepare onboarding materials for new employees.', 'high', 'in_progress'],
                ['HR', 'Update employee records', 'Review and update employee information.', 'medium', 'pending'],
                ['HR', 'Schedule team interviews', 'Coordinate interviews for open positions.', 'high', 'pending'],
                ['HR', 'Prepare training session', 'Organize the next employee training session.', 'medium', 'completed'],
                ['HR', 'Review leave requests', 'Review outstanding employee leave requests.', 'low', 'pending'],

                ['Finance', 'Prepare monthly budget', 'Prepare the monthly departmental budget.', 'urgent', 'in_progress'],
                ['Finance', 'Review expense reports', 'Check submitted expense reports.', 'high', 'pending'],
                ['Finance', 'Update payment records', 'Update and verify payment records.', 'medium', 'completed'],
                ['Finance', 'Prepare financial report', 'Prepare the monthly financial report.', 'high', 'pending'],
                ['Finance', 'Audit invoices', 'Review invoices and supporting documents.', 'medium', 'in_progress'],

                ['Marketing', 'Plan social media campaign', 'Prepare the next social media campaign.', 'high', 'in_progress'],
                ['Marketing', 'Update company website', 'Review and update website content.', 'medium', 'pending'],
                ['Marketing', 'Prepare product brochure', 'Design content for the product brochure.', 'medium', 'completed'],
                ['Marketing', 'Analyze campaign results', 'Review the performance of recent campaigns.', 'high', 'pending'],
                ['Marketing', 'Plan customer survey', 'Prepare a customer feedback survey.', 'low', 'in_progress'],
            ];

            // 7. Insert tasks and related demo data
            foreach ($taskData as $index => $data) {

                [$department, $title, $description, $priority, $status] = $data;

                $managerId = $managers[$department];
                $employeeId = $employees[$department][$index % 2];
                $departmentId = $departments[$department];

                // Find existing demo task or create it
                $task = DB::table('tasks')
                    ->where('title', $title)
                    ->where('department_id', $departmentId)
                    ->where('created_by', $managerId)
                    ->first();

                if (!$task) {

                    $taskId = DB::table('tasks')->insertGetId([
                        'title' => $title,
                        'description' => $description,
                        'status' => $status,
                        'priority' => $priority,
                        'due_date' => now()->addDays(7 + $index)->toDateTimeString(),
                        'completed_at' => $status === 'completed'
                            ? now()->toDateTimeString()
                            : null,
                        'created_by' => $managerId,
                        'department_id' => $departmentId,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);

                } else {
                    $taskId = $task->id;
                }

                // 8. Assign manager and employee without duplicates
                foreach ([
                    [$managerId, 1],
                    [$employeeId, 0],
                ] as [$userId, $responsible]) {

                    DB::table('task_assignments')->updateOrInsert(
                        [
                            'task_id' => $taskId,
                            'user_id' => $userId,
                        ],
                        [
                            'is_responsible' => $responsible,
                            'assigned_at' => now(),
                        ]
                    );
                }

                // 9. Add comment without duplicates
                $comment = "Demo update: work on {$title} is being tracked.";

                $commentExists = DB::table('task_comments')
                    ->where('task_id', $taskId)
                    ->where('user_id', $employeeId)
                    ->where('comment', $comment)
                    ->exists();

                if (!$commentExists) {
                    DB::table('task_comments')->insert([
                        'task_id' => $taskId,
                        'user_id' => $employeeId,
                        'comment' => $comment,
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
                }

                // 10. Add history without duplicates
                $historyExists = DB::table('task_history')
                    ->where('task_id', $taskId)
                    ->where('user_id', $managerId)
                    ->where('action', 'demo_task_created')
                    ->where('new_value', $title)
                    ->exists();

                if (!$historyExists) {
                    DB::table('task_history')->insert([
                        'task_id' => $taskId,
                        'user_id' => $managerId,
                        'action' => 'demo_task_created',
                        'new_value' => $title,
                        'created_at' => now(),
                    ]);
                }

                // 11. Add notification without duplicates
                $notificationExists = DB::table('notifications')
                    ->where('user_id', $employeeId)
                    ->where('task_id', $taskId)
                    ->where('title', 'New demo task assigned')
                    ->exists();

                if (!$notificationExists) {
                    DB::table('notifications')->insert([
                        'user_id' => $employeeId,
                        'task_id' => $taskId,
                        'title' => 'New demo task assigned',
                        'message' => "You have been assigned: {$title}",
                        'type' => 'task_assigned',
                        'is_read' => 0,
                        'created_at' => now(),
                    ]);
                }
            }
        });

        $this->command?->info('Demo data created successfully.');
    }
}

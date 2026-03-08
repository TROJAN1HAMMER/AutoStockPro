'use client';

import React, { useState, useEffect } from 'react';
import { Tooltip, TooltipContent, TooltipProvider, TooltipTrigger } from '@/components/ui/tooltip';
import { ChevronLeft, ChevronRight, CalendarIcon } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { motion } from 'framer-motion';
import { format, addDays, eachDayOfInterval, startOfMonth, endOfMonth, isSameMonth, isSameDay, addMonths, getDay, isToday, parseISO, differenceInDays } from 'date-fns';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger, DialogDescription } from '@/components/ui/dialog';
import { ScrollArea } from '@/components/ui/scroll-area';

export const DateChange = ({ handleDateChange, currentDate }) => {
  const [isCalendarOpen, setIsCalendarOpen] = useState(false);
  const [selectedMonth, setSelectedMonth] = useState(new Date());
  const [selectedDate, setSelectedDate] = useState(new Date());
  const [initialDate, setInitialDate] = useState(new Date());

  useEffect(() => {
    const parsedDate = currentDate instanceof Date ? currentDate : parseISO(currentDate);
    setSelectedDate(parsedDate);
    setSelectedMonth(parsedDate);
    setInitialDate(parsedDate);
  }, [currentDate]);

  const handleDaySelect = (day) => {
    const daysDifference = differenceInDays(day, initialDate);
    const sel = selectedDate;
    setSelectedDate(day);
    handleDateChange(daysDifference);
    setIsCalendarOpen(false);
    if(daysDifference >= 0) {
      handleNextDay();
    }
  };

  const daysInMonth = eachDayOfInterval({
    start: startOfMonth(selectedMonth),
    end: endOfMonth(selectedMonth),
  });

  const startDayOfWeek = getDay(startOfMonth(selectedMonth));

  const nextMonth = () => setSelectedMonth(addMonths(selectedMonth, 1));
  const prevMonth = () => setSelectedMonth(addMonths(selectedMonth, -1));

  const handlePreviousDay = () => {
    const newDate = addDays(selectedDate, -1);
    const daysDifference = differenceInDays(newDate, initialDate);
    setSelectedDate(newDate);
    handleDateChange(daysDifference);
  };

  const handleNextDay = () => {
    const newDate = addDays(selectedDate, 1);
    const daysDifference = differenceInDays(newDate, initialDate);
    setSelectedDate(newDate);
    handleDateChange(daysDifference);
  };

  return (
    <div>
      <div className="flex items-center justify-center mt-6 gap-4">
        <TooltipProvider>
          <Tooltip>
            <TooltipTrigger asChild>
              <Button
                variant="ghost"
                size="icon"
                onClick={handlePreviousDay}
                className="hover:bg-primary/10 transition-colors duration-300"
              >
                <ChevronLeft className="h-6 w-6" />
              </Button>
            </TooltipTrigger>
            <TooltipContent>Previous Day</TooltipContent>
          </Tooltip>
        </TooltipProvider>

        <Dialog open={isCalendarOpen} onOpenChange={setIsCalendarOpen}>
          <DialogTrigger asChild>
            <motion.div
              key={selectedDate.toISOString()}
              initial={{ opacity: 0, scale: 0.9 }}
              animate={{ opacity: 1, scale: 1 }}
              exit={{ opacity: 0, scale: 0.9 }}
              className="flex items-center bg-white border dark:bg-gray-800 px-6 py-3 rounded-full shadow-md cursor-pointer"
            >
              <CalendarIcon className="h-5 w-5 mr-3 text-primary" />
              <span className="text-xl font-medium">
                {format(selectedDate, 'eee, MMM dd')}
              </span>
            </motion.div>
          </DialogTrigger>
          <DialogContent className="sm:max-w-[400px]" aria-describedby="dialog-description">
          <DialogDescription></DialogDescription>
            <DialogHeader>
              <DialogTitle></DialogTitle>
            </DialogHeader>
            <p id="dialog-description" className="sr-only">
              Use the calendar below to select a date.
            </p>
            <div className="px-4">
              <div className="flex justify-between items-center mb-4">
                <Button variant="outline" size="sm" onClick={prevMonth}>
                  <ChevronLeft className="h-4 w-4" />
                </Button>
                <h2 className="text-lg font-semibold">
                  {format(selectedMonth, 'MMMM yyyy')}
                </h2>
                <Button variant="outline" size="sm" onClick={nextMonth}>
                  <ChevronRight className="h-4 w-4" />
                </Button>
              </div>
              <ScrollArea className="h-[350px] border rounded-md">
                <div className="grid grid-cols-7 gap-2 p-4">
                  {['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].map((day) => (
                    <div key={day} className="text-center font-medium text-sm py-2">
                      {day}
                    </div>
                  ))}
                  {Array.from({ length: startDayOfWeek }).map((_, index) => (
                    <div key={`empty-${index}`} className="h-10 w-10" />
                  ))}
                  {daysInMonth.map((day) => (
                    <Button
                      key={day.toString()}
                      variant="ghost"
                      className={`h-10 w-10 p-0 font-normal ${
                        isSameMonth(day, selectedMonth)
                          ? 'text-gray-900 dark:text-gray-100'
                          : 'text-gray-400 dark:text-gray-600'
                      } ${
                        isToday(day)
                          ? 'bg-blue-100 text-blue-600 hover:bg-blue-200'
                          : ''
                      } ${
                        isSameDay(day, selectedDate)
                          ? 'bg-primary text-primary-foreground hover:bg-primary hover:text-primary-foreground'
                          : ''
                      }`}
                      disabled={!isSameMonth(day, selectedMonth)}
                      onClick={() => handleDaySelect(day)}
                    >
                      {format(day, 'd')}
                    </Button>
                  ))}
                </div>
              </ScrollArea>
            </div>
          </DialogContent>
        </Dialog>

        <TooltipProvider>
          <Tooltip>
            <TooltipTrigger asChild>
              <Button
                variant="ghost"
                size="icon"
                onClick={handleNextDay}
                className="hover:bg-primary/10 transition-colors duration-300"
              >
                <ChevronRight className="h-6 w-6" />
              </Button>
            </TooltipTrigger>
            <TooltipContent>Next Day</TooltipContent>
          </Tooltip>
        </TooltipProvider>
      </div>
    </div>
  );
};

